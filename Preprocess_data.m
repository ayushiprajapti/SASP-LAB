%% ================================
% PREPROCESSING SCRIPT
% ================================
clear; clc; close all;

% Parameters
fs = 16000; % Target sample rate
inputPath = "recordings";           % Original recordings folder
outputPath = "processed_recordings"; % Preprocessed recordings folder

% Create output folder if not exists
if ~exist(outputPath, "dir")
    mkdir(outputPath);
end

% Get list of wav files
files = dir(fullfile(inputPath, "*.wav"));

for i = 1:length(files)
    % Load audio
    [audioIn, fsIn] = audioread(fullfile(files(i).folder, files(i).name));
    
    % Convert to mono (if stereo)
    audioIn = mean(audioIn, 2);
    
    % Resample if needed, Ensures all audio has the target sampling rate
    if fsIn ~= fs
        audioIn = resample(audioIn, fs, fsIn);
    end
    
    % Normalize amplitude, to prevent clipping and standardize input energy
    audioIn = audioIn / max(abs(audioIn) + eps);
    
    % Save preprocessed file
    outFile = fullfile(outputPath, files(i).name);
    audiowrite(outFile, audioIn, fs);
    
    fprintf("Processed: %s -> %s\n", files(i).name, outFile);
end

disp("✅ Preprocessing complete! Files saved in 'processed_recordings' folder.");
