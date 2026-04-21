% TRAIN_MODEL
% Loads the synthetic dataset, normalizes features,
% trains a Random Forest classifier, evaluates it,
% and saves the trained model ready for prediction.

clc; clear; close all;

%% ---- 1. Load dataset ----
load('../data/heart_dataset.mat', 'T');
fprintf('Dataset loaded: %d rows, %d columns\n', height(T), width(T));

%% ---- 2. Extract features and labels ----
feature_names = {'HR','SBP','DBP','EF','CO','SpO2','HRV_sdnn','SVR'};
X = table2array(T(:, feature_names));   % 3500 x 8 numeric matrix
y = T.Label;                            % 3500 x 1 label vector (0-6)
 
condition_names = {'Healthy','AFib','Bradycardia','Tachycardia', ...
                   'Heart Failure','CAD','Valve Disorder'};

fprintf('Features: %s\n', strjoin(feature_names, ', '));
fprintf('Classes : %s\n', strjoin(condition_names, ', '));

%% ---- 3. Normalize features (z-score) ----
% CRITICAL: save mu and sigma — you must use the SAME values at prediction time
[X_norm, mu, sigma] = zscore(X);

% Save normalization params immediately
norm_params.mu       = mu;
norm_params.sigma    = sigma;
norm_params.features = feature_names;
save('../data/norm_params.mat', 'norm_params');
fprintf('\nNormalization params saved to data/norm_params.mat\n');

%% ---- 4. Train / validation split (80/20, stratified) ----
rng(42);
cv = cvpartition(y, 'HoldOut', 0.2, 'Stratify', true);

X_train = X_norm(cv.training, :);
y_train = y(cv.training);
X_val   = X_norm(cv.test, :);
y_val   = y(cv.test);

fprintf('\nTrain size: %d rows\n', size(X_train,1));
fprintf('Val size  : %d rows\n',   size(X_val,1));

%% ---- 5. Train Random Forest ----
fprintf('\nTraining Random Forest (200 trees)...\n');
tic;

rf_model = TreeBagger(200, X_train, y_train, ...
    'Method',          'classification', ...
    'NumPredictorsToSample', 'all', ...  % use all 8 features per split
    'MinLeafSize',     1, ...
    'OOBPrediction',   'on', ...         % out-of-bag error estimate
    'OOBPredictorImportance', 'on');     % feature importance

elapsed = toc;
fprintf('Training complete in %.1f seconds.\n', elapsed);

%% ---- 6. Out-of-bag error (free estimate during training) ----
oob_error = oobError(rf_model);
fprintf('OOB error after 200 trees: %.2f%%\n', oob_error(end)*100);

%% ---- 7. Validate on held-out 20% ----
[y_pred_cell, scores] = predict(rf_model, X_val);
y_pred = str2double(y_pred_cell);       % convert cell array of strings to numbers

val_accuracy = mean(y_pred == y_val) * 100;
fprintf('Validation accuracy: %.2f%%\n', val_accuracy);

%% ---- 8. Confusion matrix ----
figure('Name','Confusion Matrix','Position',[100 100 700 600]);
cm = confusionmat(y_val, y_pred);
confusionchart(y_val, y_pred, ...
    'ClassLabels', condition_names, ...
    'Title',       sprintf('Validation Confusion Matrix  (Acc = %.1f%%)', val_accuracy), ...
    'RowSummary',  'row-normalized', ...
    'ColumnSummary','column-normalized');

%% ---- 9. Feature importance plot ----
figure('Name','Feature Importance','Position',[100 100 650 400]);
importance = rf_model.OOBPermutedPredictorDeltaError;
[sorted_imp, sort_idx] = sort(importance, 'descend');
barh(sorted_imp, 'FaceColor', [0.2 0.5 0.8]);
yticks(1:numel(feature_names));
yticklabels(feature_names(sort_idx));
xlabel('Mean decrease in accuracy (OOB permutation)');
title('Feature importance — Random Forest');
grid on; set(gca, 'YDir', 'reverse');

%% ---- 10. Per-class accuracy breakdown ----
fprintf('\nPer-class accuracy:\n');
fprintf('%-20s  Correct  Total  Accuracy\n', 'Condition');
fprintf('%s\n', repmat('-',1,50));
for c = 0:6
    mask     = (y_val == c);
    correct  = sum(y_pred(mask) == c);
    total    = sum(mask);
    acc      = 100 * correct / total;
    fprintf('%-20s  %4d     %4d   %.1f%%\n', condition_names{c+1}, correct, total, acc);
end

%% ---- 11. Save model ----
save('../data/rf_model.mat', 'rf_model');
fprintf('\nModel saved to data/rf_model.mat\n');
fprintf('Ready for Phase 4 — real-time prediction.\n');