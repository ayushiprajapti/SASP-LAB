% DATA COLLECTION SCRIPT

clear; clc; close all;

% Parameters
fs = 16000;              % Sampling rate
duration = 3;            % Record length (seconds)
numSamples = 15;         % How many samples for each class
recordingsPath = "recordings"; 

% Create folder if not exists
if ~exist(recordingsPath, "dir")
    mkdir(recordingsPath);
end

%% Record "HELP" samples
disp("=== Recording HELP samples ===");
recObj = audiorecorder(fs, 16, 1); 

for i = 1:numSamples
    fprintf("Sample %d/%d: Say HELP after the beep...\n", i, numSamples);
    pause(1); beep; % signal start
    recordblocking(recObj, duration);
    audioData = getaudiodata(recObj);

    % Save audio file
    filename = fullfile(recordingsPath, sprintf("help%d.wav", i));
    audiowrite(filename, audioData, fs);
    disp("Saved: " + filename);
    pause(1);
end

%% Record "NOT HELP" samples
disp("=== Recording NOT HELP samples ===");
for i = 1:numSamples
    fprintf("Sample %d/%d: Say something else / stay silent / make noise...\n", i, numSamples);
    pause(1); beep;
    recordblocking(recObj, duration);
    audioData = getaudiodata(recObj);

    % Save audio file
    filename = fullfile(recordingsPath, sprintf("nothelp%d.wav", i));
    audiowrite(filename, audioData, fs);
    disp("Saved: " + filename);
    pause(1);
end

disp("Data collection complete! All files saved in 'recordings' folder.");