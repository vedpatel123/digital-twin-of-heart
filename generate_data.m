% GENERATE_DATA
% Generates synthetic training data for all heart conditions.
% No Simulink blocks needed — pure MATLAB simulation with noise.
% Output: heart_dataset.mat and heart_dataset.csv in the data/ folder.

clc; clear;

%% ---- Settings ----
n_samples   = 500;    % samples per condition (500 x 7 = 3500 rows total)
noise_level = 0.03;   % 3% Gaussian noise to simulate real measurement variation
rng(42);              % fix random seed so results are reproducible

conditions = {'healthy','afib','bradycardia','tachycardia', ...
              'heart_failure','cad','valve_disorder'};

fields = {'HR','SBP','DBP','EF','CO','SpO2','HRV_sdnn','SVR'};

%% ---- Pre-allocate storage ----
total_rows = n_samples * numel(conditions);

HR       = zeros(total_rows, 1);
SBP      = zeros(total_rows, 1);
DBP      = zeros(total_rows, 1);
EF       = zeros(total_rows, 1);
CO       = zeros(total_rows, 1);
SpO2     = zeros(total_rows, 1);
HRV_sdnn = zeros(total_rows, 1);
SVR      = zeros(total_rows, 1);
Label    = zeros(total_rows, 1);
Condition= cell(total_rows, 1);

%% ---- Simulate each condition ----
row = 1;

for c = 1:numel(conditions)
    cond  = conditions{c};
    p     = heart_params(cond);

    fprintf('Generating %d samples for: %s\n', n_samples, cond);

    for s = 1:n_samples

        % Sample uniformly from the physiological range
        hr_val  = p.HR(1)  + (p.HR(2)  - p.HR(1))  * rand();
        sbp_val = p.SBP(1) + (p.SBP(2) - p.SBP(1)) * rand();
        dbp_val = p.DBP(1) + (p.DBP(2) - p.DBP(1)) * rand();
        ef_val  = p.EF(1)  + (p.EF(2)  - p.EF(1))  * rand();
        co_val  = p.CO(1)  + (p.CO(2)  - p.CO(1))  * rand();
        sp_val  = p.SpO2(1)+ (p.SpO2(2)- p.SpO2(1))* rand();
        hrv_val = p.HRV_sdnn(1) + (p.HRV_sdnn(2) - p.HRV_sdnn(1)) * rand();
        svr_val = p.SVR(1) + (p.SVR(2) - p.SVR(1)) * rand();

        % Add Gaussian noise (proportional to signal magnitude)
        hr_val  = hr_val  * (1 + noise_level * randn());
        sbp_val = sbp_val * (1 + noise_level * randn());
        dbp_val = dbp_val * (1 + noise_level * randn());
        ef_val  = ef_val  * (1 + noise_level * randn());
        co_val  = co_val  * (1 + noise_level * randn());
        sp_val  = sp_val  * (1 + noise_level * randn());
        hrv_val = hrv_val * (1 + noise_level * randn());
        svr_val = svr_val * (1 + noise_level * randn());

        % Clamp to physiologically valid ranges
        hr_val  = max(20,  min(250, hr_val));
        sbp_val = max(60,  min(250, sbp_val));
        dbp_val = max(30,  min(150, dbp_val));
        ef_val  = max(5,   min(85,  ef_val));
        co_val  = max(0.5, min(15,  co_val));
        sp_val  = max(70,  min(100, sp_val));
        hrv_val = max(1,   min(300, hrv_val));
        svr_val = max(200, min(3000,svr_val));

        % Store
        HR(row)       = round(hr_val, 1);
        SBP(row)      = round(sbp_val, 1);
        DBP(row)      = round(dbp_val, 1);
        EF(row)       = round(ef_val, 1);
        CO(row)       = round(co_val, 2);
        SpO2(row)     = round(sp_val, 1);
        HRV_sdnn(row) = round(hrv_val, 1);
        SVR(row)      = round(svr_val, 0);
        Label(row)    = p.label;
        Condition{row}= cond;

        row = row + 1;
    end
end

%% ---- Shuffle rows (important for ML training) ----
idx = randperm(total_rows);
HR       = HR(idx);
SBP      = SBP(idx);
DBP      = DBP(idx);
EF       = EF(idx);
CO       = CO(idx);
SpO2     = SpO2(idx);
HRV_sdnn = HRV_sdnn(idx);
SVR      = SVR(idx);
Label    = Label(idx);
Condition= Condition(idx);

%% ---- Build MATLAB table ----
T = table(HR, SBP, DBP, EF, CO, SpO2, HRV_sdnn, SVR, Label, Condition);

%% ---- Save ----
if ~exist('../data', 'dir'), mkdir('../data'); end

save('../data/heart_dataset.mat', 'T');
writetable(T, '../data/heart_dataset.csv');

fprintf('\nDone! %d total rows saved.\n', total_rows);
fprintf('Files written to HeartTwin/data/\n');

%% ---- Quick sanity check ----
fprintf('\nClass distribution:\n');
for c = 1:numel(conditions)
    n = sum(T.Label == (c-1));
    fprintf('  label %d | %-15s : %d samples\n', c-1, conditions{c}, n);
end

fprintf('\nFirst 5 rows of dataset:\n');
disp(T(1:5, :))