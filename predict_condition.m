function result = predict_condition(HR, SBP, DBP, EF, CO, SpO2, HRV_sdnn, SVR)
% PREDICT_CONDITION  Takes real patient values and returns a diagnosis.
%
% Usage:
%   result = predict_condition(72, 122, 80, 62, 5.2, 98, 55, 1050)
%
% Inputs:
%   HR        Heart rate (bpm)
%   SBP       Systolic blood pressure (mmHg)
%   DBP       Diastolic blood pressure (mmHg)
%   EF        Ejection fraction (%)
%   CO        Cardiac output (L/min)
%   SpO2      Oxygen saturation (%)
%   HRV_sdnn  HRV std of RR intervals (ms)
%   SVR       Systemic vascular resistance (dyn.s/cm5)

%% ---- Load model and norm params ----
persistent rf norm;
if isempty(rf)
    fprintf('Loading model...\n');
    data_dir  = 'C:\Users\ved85\OneDrive\Desktop\HeartTwin\data';
    loaded    = load(fullfile(data_dir, 'rf_model.mat'),    'rf_model');
    norm_data = load(fullfile(data_dir, 'norm_params.mat'), 'norm_params');
    rf   = loaded.rf_model;
    norm = norm_data.norm_params;
    fprintf('Model loaded successfully.\n');
end

condition_names = {'Healthy','AFib','Bradycardia','Tachycardia', ...
                   'Heart Failure','CAD','Valve Disorder'};

%% ---- Validate inputs ----
raw    = [HR, SBP, DBP, EF, CO, SpO2, HRV_sdnn, SVR];
limits = [20 250; 60 250; 30 150; 5 85; 0.5 15; 70 100; 1 300; 200 3000];
names  = {'HR','SBP','DBP','EF','CO','SpO2','HRV_sdnn','SVR'};

for i = 1:numel(raw)
    if raw(i) < limits(i,1) || raw(i) > limits(i,2)
        warning('"%s" value %.1f is outside valid range [%.0f, %.0f]', ...
            names{i}, raw(i), limits(i,1), limits(i,2));
    end
end

%% ---- Normalize using training parameters ----
X = (raw - norm.mu) ./ norm.sigma;

%% ---- Predict ----
[label_cell, scores] = predict(rf, X);
label      = str2double(label_cell{1});
probs      = scores(1, :) * 100;
confidence = max(probs);

%% ---- Build result struct ----
result.label      = label;
result.condition  = condition_names{label + 1};
result.confidence = confidence;
result.all_probs  = probs;

%% ---- Print report ----
fprintf('\n================================================\n');
fprintf('  HEART CONDITION PREDICTION REPORT\n');
fprintf('================================================\n');
fprintf('  Input values:\n');
fprintf('    HR        : %.1f bpm\n',        HR);
fprintf('    SBP/DBP   : %.0f/%.0f mmHg\n', SBP, DBP);
fprintf('    EF        : %.1f %%\n',         EF);
fprintf('    CO        : %.2f L/min\n',      CO);
fprintf('    SpO2      : %.1f %%\n',         SpO2);
fprintf('    HRV_sdnn  : %.1f ms\n',         HRV_sdnn);
fprintf('    SVR       : %.0f dyn.s/cm5\n',  SVR);
fprintf('------------------------------------------------\n');
fprintf('  PREDICTION   : %s\n',             result.condition);
fprintf('  CONFIDENCE   : %.1f%%\n',         result.confidence);
fprintf('------------------------------------------------\n');
fprintf('  All class probabilities:\n');
for i = 1:numel(condition_names)
    bar_len = round(probs(i) / 2);
    bar_str = repmat('|', 1, bar_len);
    fprintf('    %-15s  %5.1f%%  %s\n', condition_names{i}, probs(i), bar_str);
end
fprintf('================================================\n\n');

end