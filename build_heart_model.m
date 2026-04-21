% BUILD_HEART_MODEL  Programmatically creates the Simulink heart twin.
% Run this once — it creates HeartModel.slx in the models/ folder.

modelName = 'HeartModel';

% Close if already open, then create fresh
if bdIsLoaded(modelName), close_system(modelName, 0); end
new_system(modelName);
open_system(modelName);

%% --- Input: Condition parameters (from MATLAB workspace) ---
% We'll feed these as Constant blocks, swapped per condition at runtime.

conditions = {'HR','SBP','DBP','EF','CO','SpO2','HRV_sdnn','SVR'};
units      = {'bpm','mmHg','mmHg','%','L/min','%','ms','dyn.s/cm5'};

xStart = 30;
for i = 1:numel(conditions)
    blockPath = [modelName '/Input_' conditions{i}];
    add_block('simulink/Sources/Constant', blockPath, ...
        'Value', conditions{i}, ...   % reads from workspace variable
        'Position', [xStart, 50, xStart+60, 80]);
    xStart = xStart + 90;
end

%% --- Noise injection: add Gaussian noise to each signal ---
% This models real-world measurement noise & biological variation.

xStart = 30;
for i = 1:numel(conditions)
    noisePath = [modelName '/Noise_' conditions{i}];
    add_block('simulink/Sources/Band-Limited White Noise', noisePath, ...
        'Cov', '0.01', ...            % noise power — tune this
        'Position', [xStart, 130, xStart+60, 160]);
    
    sumPath = [modelName '/Sum_' conditions{i}];
    add_block('simulink/Math Operations/Add', sumPath, ...
        'Inputs', '++', ...
        'Position', [xStart, 200, xStart+40, 230]);
    
    % Wire: Constant → Sum, Noise → Sum
    add_line(modelName, ...
        ['Input_' conditions{i} '/1'], ['Sum_' conditions{i} '/1']);
    add_line(modelName, ...
        ['Noise_' conditions{i} '/1'], ['Sum_' conditions{i} '/2']);
    
    xStart = xStart + 90;
end

%% --- Output: To Workspace blocks ---
xStart = 30;
for i = 1:numel(conditions)
    outPath = [modelName '/Out_' conditions{i}];
    add_block('simulink/Sinks/To Workspace', outPath, ...
        'VariableName', ['out_' conditions{i}], ...
        'SaveFormat', 'Array', ...
        'Position', [xStart, 290, xStart+80, 320]);
    
    add_line(modelName, ...
        ['Sum_' conditions{i} '/1'], ['Out_' conditions{i} '/1']);
    
    xStart = xStart + 90;
end

%% --- Simulation settings ---
set_param(modelName, 'StopTime', '10');       % 10 seconds per run
set_param(modelName, 'FixedStep', '0.01');    % 100Hz sample rate
set_param(modelName, 'SolverType', 'Fixed-step');
set_param(modelName, 'Solver', 'ode4');       % Runge-Kutta

%% --- Save ---
save_system(modelName, 'models/HeartModel.slx');
disp('HeartModel.slx created successfully.');