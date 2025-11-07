%% ================================
% FEATURE EXTRACTION SCRIPT
% ================================
%Converts the audio waveform (which is hard to classify) into a compact, 
% representative numerical feature vector (which is easy for a classifier to handle

clear; clc; close all;

% Paths
inputPath = "processed_recordings";
outputFile = "features_dataset.mat";  % will save features + labels here

% Target sample rate
fs = 16000;

% Feature extractor setup
afe = audioFeatureExtractor( ...
    "SampleRate", fs, ...
    "mfcc", true, ... %compact representation of the short-term power spectrum of a sound,timbre and the shape of the vocal tract during speech
    "spectralCentroid", true, ... %average frequency of the power spectrum. distinguish between sharp, spoken words and low-frequency noise.
    "zerocrossrate", true); %differentiate between voiced speech and unvoiced sounds 

% Get list of files
files = dir(fullfile(inputPath, "*.wav"));

allFeatures = [];
allLabels = [];

for i = 1:length(files)
    % Load audio
    [audioIn, ~] = audioread(fullfile(files(i).folder, files(i).name));

    % Extract features
    feats = extract(afe, audioIn);

    % Average across time frames (1 row per file)
    featsMean = mean(feats,1);

    % Append to dataset
    allFeatures = [allFeatures; featsMean];

    % Label assignment based on filename
    if contains(lower(files(i).name), "help")
        allLabels = [allLabels; "HELP"];
    else
        allLabels = [allLabels; "NOISE"];
    end
end

% Save dataset
save(outputFile, "allFeatures", "allLabels");

disp("✅ Feature extraction complete! Features saved in 'features_dataset.mat'");
