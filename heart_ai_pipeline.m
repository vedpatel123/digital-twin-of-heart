%% === HEART DIGITAL TWIN — Fixed Pipeline ===

conditions  = ["Bradycardia", "Normal", "Tachycardia"];
frequencies = [0.8, 1.2, 2.0];

all_features = [];
all_labels   = [];

%% Ask frequency FIRST before training loop
test_freq = input('Enter test frequency (0.8 / 1.2 / 1.8 / 2.0): ');

%% Training loop
for i = 1:3
    set_param('Heart_Digital_Twin/P_wave',   'Frequency', num2str(frequencies(i)));
    set_param('Heart_Digital_Twin/QRS_wave', 'Period',    num2str(1/frequencies(i)));
    set_param('Heart_Digital_Twin/T_wave',   'Frequency', num2str(frequencies(i)));
    set_param('Heart_Digital_Twin', 'SimulationCommand', 'update');

    sim('Heart_Digital_Twin');
    ecg_signal = out.ecg_signal;

    n        = length(ecg_signal);
    min_dist = max(1, floor(n/20));
    [~, locs] = findpeaks(ecg_signal, 'MinPeakDistance', min_dist);

    hr      = length(locs) * 6;
    RR      = diff(locs);
    mean_RR = mean(RR);
    sig_std = std(ecg_signal);

    all_features = [all_features; hr, mean_RR, sig_std];
    all_labels   = [all_labels; conditions(i)];

    fprintf('Condition: %s | HR: %d BPM\n', conditions(i), hr);
end

%% Train model
labels_cat = categorical(all_labels);
model      = fitctree(all_features, labels_cat);
disp('Model trained!');

%% Test with user frequency — SET AFTER training loop
set_param('Heart_Digital_Twin/P_wave',   'Frequency', num2str(test_freq));
set_param('Heart_Digital_Twin/QRS_wave', 'Period',    num2str(1/test_freq));
set_param('Heart_Digital_Twin/T_wave',   'Frequency', num2str(test_freq));
set_param('Heart_Digital_Twin', 'SimulationCommand', 'update');

sim('Heart_Digital_Twin');
ecg_signal = out.ecg_signal;

n        = length(ecg_signal);
min_dist = max(1, floor(n/20));
[pks, locs] = findpeaks(ecg_signal, 'MinPeakDistance', min_dist);

hr      = length(locs) * 6;
RR      = diff(locs);
mean_RR = mean(RR);
sig_std = std(ecg_signal);

prediction = predict(model, [hr, mean_RR, sig_std]);
fprintf('\n--- PREDICTION ---\n');
fprintf('Heart Rate : %d BPM\n', hr);
fprintf('Condition  : %s\n', string(prediction));