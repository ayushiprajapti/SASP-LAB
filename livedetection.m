%% liveDetection_robust.m (with silence check)
% Robust live detection that does NOT assume variable names in trainedModel.mat

clear; clc; close all;

% --------- Load trained model robustly ---------
fn = "trainedModel.mat";
if ~isfile(fn)
    error("File '%s' not found. Save your trained classifier to this file first.", fn);
end

S = load(fn);                 
vars = fieldnames(S);

model = [];
modelVar = "";

% 1) try common variable names first
candidates = {'classifier','mdl','model','bestModel','best_model','trainedModel','SVMModel','ens','Mdl'};
for i = 1:numel(candidates)
    if isfield(S, candidates{i})
        cand = S.(candidates{i});
        if isobject(cand) && ismethod(cand, 'predict')
            model = cand;
            modelVar = candidates{i};
            break;
        end
    end
end

% 2) if none of the common names matched, scan all variables and pick first object with predict method
if isempty(model)
    for i = 1:numel(vars)
        cand = S.(vars{i});
        try
            if isobject(cand) && ismethod(cand, 'predict')
                model = cand;
                modelVar = vars{i};
                break;
            end
        catch
        end
    end
end

if isempty(model)
    error("No model object with a 'predict' method was found in '%s'.", fn);
end

fprintf("Loaded model variable '%s' of class '%s'.\n", modelVar, class(model));

% --------- Optional: load saved scaler (if present) ---------
mu = [];
sigma = [];
if isfield(S,'mu') && isfield(S,'sigma')
    mu = S.mu; sigma = S.sigma;
elseif isfield(S,'meanVec') && isfield(S,'stdVec')
    mu = S.meanVec; sigma = S.stdVec;
end
if ~isempty(mu)
    fprintf("Found saved scaling parameters; will apply (feature - mu) ./ sigma before prediction.\n");
end

% --------- Feature extraction setup ---------
fs = 16000;
duration = 2;                   % seconds per chunk
silenceThreshold = 0.001;       % energy threshold for silence

if exist('extractFeatures','file') == 2
    useCustom = true;
    fprintf("Using custom function 'extractFeatures(audio, fs)'.\n");
else
    useCustom = false;
    afe = audioFeatureExtractor( ...
        'SampleRate', fs, ...
        'mfcc', true, ...
        'spectralCentroid', true, ...
        'zerocrossrate', true);
    fprintf("No custom extractor found — using built-in audioFeatureExtractor fallback.\n");
end

% --------- Start microphone ---------- 
recObj = audiorecorder(fs, 16, 1);
disp("Live detection started. Say 'HELP' to trigger alert. Press Ctrl+C to stop.");

while true
    try
        recordblocking(recObj, duration);
        audioIn = getaudiodata(recObj);
        audioIn = audioIn / (max(abs(audioIn)) + eps);   % normalize amplitude

        % --- SILENCE CHECK ---
        energy = sum(audioIn.^2);
        if energy < silenceThreshold
            disp("Silence detected, skipping classification...");
            continue;   % skip prediction for silent frames
        end

        % Extract features (1 x D)
        if useCustom
            featVec = extractFeatures(audioIn, fs);      % user-defined function expected to return row vector
        else
            F = extract(afe, audioIn);                   % frames x features
            featVec = mean(F, 1);                        % 1 x D
        end

        % Ensure row vector
        if iscolumn(featVec)
            featVec = featVec.';
        end

        % Apply saved scaling if available
        if ~isempty(mu) && ~isempty(sigma)
            if numel(mu) == size(featVec,2)
                featVec = (featVec - mu) ./ sigma;
            else
                warning("Saved scaler length does not match feature length. Skipping rescaling.");
            end
        end

        % Predict (predict expects rows = observations)
        try
            pred = predict(model, featVec);
        catch err
            warning("Prediction failed: %s", err.message);
            continue;
        end

        % Convert prediction to char for printing
        if iscategorical(pred) || isstring(pred) || ischar(pred)
            label = char(pred);
        else
            label = string(pred);
        end

        fprintf("[%s] Prediction: %s\n", datestr(now,'HH:MM:SS'), label);

        if strcmpi(label, 'HELP') || strcmpi(label, 'HELPDETECTED') || strcmpi(label,'HELP!')
            % Trigger alert
            fprintf("🚨 ALERT: HELP detected!\n");
            fsBeep = 8000;
            t = 0:1/fsBeep:0.3;
            beepSound = sin(2*pi*800*t);
            sound(beepSound, fsBeep);

            % Log event
            fid = fopen('alert_log.txt','a');
            if fid ~= -1
                fprintf(fid, "HELP detected at %s\n", datestr(now));
                fclose(fid);
            end
        end

    catch ME
        fprintf("Error in loop: %s\n", ME.message);
    end
end
