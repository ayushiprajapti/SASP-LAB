%% ================================
% CLASSIFICATION OF SPEECH COMMANDS
% ================================

clear; clc; close all;

% Load features and labels
load("features_dataset.mat");   % contains allFeatures, allLabels

% Convert labels to categorical
labelsCat = categorical(allLabels);

% Split dataset into training (80%) and testing (20%)
cv = cvpartition(labelsCat, "HoldOut", 0.2);
trainIdx = training(cv);
testIdx = test(cv);

Xtrain = allFeatures(trainIdx, :);
Ytrain = labelsCat(trainIdx);

Xtest = allFeatures(testIdx, :);
Ytest = labelsCat(testIdx);

% Train SVM classifier
classifier = fitcsvm(Xtrain, Ytrain);

% Predict on test set
Ypred = predict(classifier, Xtest);

% Evaluate performance
accuracy = sum(Ypred == Ytest) / numel(Ytest) * 100;
fprintf("Classification Accuracy: %.2f%%\n", accuracy);

% Confusion Matrix
figure;
cm = confusionchart(Ytest, Ypred);
cm.Title = "HELP vs NOISE Classification";
cm.RowSummary = "row-normalized";
cm.ColumnSummary = "column-normalized";

% ================================
% Save the trained model
% ================================
bestModel = classifier;    % your SVM model
bestName  = "SVM";         % model name
save("trainedModel.mat", "bestModel", "bestName");

disp(" Trained SVM model saved as trainedModel.mat");
