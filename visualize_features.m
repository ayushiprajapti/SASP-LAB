%% ================================
% FEATURE VISUALIZATION
% ================================
clear; clc; close all;

% Load extracted features
load("features_dataset.mat");  % contains allFeatures, allLabels

% Pick first two MFCCs for visualization (columns 1 and 2 are MFCC1, MFCC2)
featX = allFeatures(:,1);  % MFCC 1
featY = allFeatures(:,2);  % MFCC 2

% Convert labels to categorical for plotting
labelsCat = categorical(allLabels);

% Scatter plot
figure;
gscatter(featX, featY, labelsCat, "rb", "ox");
xlabel("MFCC 1");
ylabel("MFCC 2");
title("HELP vs NOISE (Feature Space)");
grid on;

