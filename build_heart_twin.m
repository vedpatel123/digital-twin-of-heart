
modelName = 'Heart_Digital_Twin';

%% --- Close and delete old model if it exists ---
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
if exist([modelName '.slx'], 'file')
    delete([modelName '.slx']);
end

%% --- Create new blank model ---
new_system(modelName);
open_system(modelName);

% Set solver settings
set_param(modelName, ...
    'StopTime',  '10', ...
    'Solver',    'ode45', ...
    'SolverType','Variable-step');

%% ============================================================
%%  ADD BLOCKS
%% ============================================================

%% 1. P_wave — Sine Wave (atrial depolarization)
add_block('simulink/Sources/Sine Wave', [modelName '/P_wave'], ...
    'Amplitude',   '0.25', ...
    'Frequency',   '1.2', ...
    'Phase',       '0', ...
    'SampleTime',  '0', ...
    'Position',    [60, 80, 120, 120]);

%% 2. QRS_wave — Pulse Generator (sharp ventricular spike)
add_block('simulink/Sources/Pulse Generator', [modelName '/QRS_wave'], ...
    'Amplitude',    '1', ...
    'Period',       '0.833', ...
    'PulseWidth',   '5', ...
    'PhaseDelay',   '0.25', ...
    'SampleTime',   '0', ...
    'Position',     [60, 180, 120, 220]);

%% 3. T_wave — Sine Wave (ventricular repolarization)
add_block('simulink/Sources/Sine Wave', [modelName '/T_wave'], ...
    'Amplitude',   '0.35', ...
    'Frequency',   '1.2', ...
    'Phase',       '1', ...
    'SampleTime',  '0', ...
    'Position',    [60, 290, 120, 330]);

%% 4. Sum block — combines P + QRS + T
add_block('simulink/Math Operations/Sum', [modelName '/ECG_Sum'], ...
    'Inputs',    '+++', ...
    'Position',  [220, 170, 260, 230]);

%% 5. Scope — view ECG waveform
add_block('simulink/Sinks/Scope', [modelName '/Scope'], ...
    'Position',  [350, 180, 410, 220]);

%% 6. To Workspace — export signal to MATLAB
add_block('simulink/Sinks/To Workspace', [modelName '/To_Workspace'], ...
    'VariableName', 'ecg_signal', ...
    'SaveFormat',   'Array', ...
    'SampleTime',   '-1', ...
    'Position',     [350, 250, 450, 290]);

%% 7. MATLAB Function block — calculates heart rate
add_block('simulink/User-Defined Functions/MATLAB Function', ...
    [modelName '/Calc_HR'], ...
    'Position', [520, 170, 620, 220]);

%% 8. Display block — shows BPM live in Simulink
add_block('simulink/Sinks/Display', [modelName '/BPM_Display'], ...
    'Position', [660, 170, 760, 210]);

%% ============================================================
%%  WRITE MATLAB FUNCTION BLOCK CODE
%% ============================================================

% Get the Stateflow chart inside the MATLAB Function block
rt = sfroot();
m  = rt.find('-isa', 'Simulink.BlockDiagram', 'Name', modelName);
b  = m.find('-isa', 'Stateflow.EMChart', 'Name', 'Calc_HR');

b.Script = sprintf([...
    'function heart_rate = calc_hr(ecg)\n', ...
    '    [~, locs] = findpeaks(ecg, ''MinPeakDistance'', 80);\n', ...
    '    heart_rate = length(locs) * 6;\n', ...
    'end\n']);

%% ============================================================
%%  CONNECT BLOCKS
%% ============================================================

% P_wave → Sum (port 1)
add_line(modelName, 'P_wave/1',    'ECG_Sum/1', 'autorouting', 'on');

% QRS_wave → Sum (port 2)
add_line(modelName, 'QRS_wave/1',  'ECG_Sum/2', 'autorouting', 'on');

% T_wave → Sum (port 3)
add_line(modelName, 'T_wave/1',    'ECG_Sum/3', 'autorouting', 'on');

% Sum → Scope
add_line(modelName, 'ECG_Sum/1',   'Scope/1',        'autorouting', 'on');

% Sum → To Workspace
add_line(modelName, 'ECG_Sum/1',   'To_Workspace/1', 'autorouting', 'on');

% Sum → MATLAB Function (Calc_HR)
add_line(modelName, 'ECG_Sum/1',   'Calc_HR/1',      'autorouting', 'on');

% MATLAB Function → Display
add_line(modelName, 'Calc_HR/1',   'BPM_Display/1',  'autorouting', 'on');

%% ============================================================
%%  SAVE AND OPEN
%% ============================================================

save_system(modelName);
open_system(modelName);

disp('==============================================');
disp(' Heart Digital Twin model built successfully!');
disp(' Model: Heart_Digital_Twin.slx');
disp(' Press RUN in Simulink to start simulation.');
disp('==============================================');