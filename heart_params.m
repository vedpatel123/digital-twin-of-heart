function params = heart_params(condition)
% HEART_PARAMS  Returns physiological parameter ranges for each condition.
%
% Usage:  params = heart_params('healthy')
%         params = heart_params('afib')
%
% Each field is [min, max] — we sample uniformly from this range
% during data generation to produce realistic variation.

switch lower(condition)

    case 'healthy'
        params.HR         = [60,  100];   % bpm
        params.SBP        = [110, 130];   % mmHg  systolic BP
        params.DBP        = [70,  85];    % mmHg  diastolic BP
        params.EF         = [55,  70];    % %     ejection fraction
        params.CO         = [4.5, 7.0];   % L/min cardiac output
        params.SpO2       = [97,  100];   % %
        params.HRV_sdnn   = [40,  100];   % ms    HRV (std of RR intervals)
        params.SVR        = [900, 1200];  % dyn.s/cm5
        params.label      = 0;            % class label

    case 'afib'
        params.HR         = [100, 175];   % irregularly fast
        params.SBP        = [110, 145];
        params.DBP        = [70,  95];
        params.EF         = [40,  60];    % mildly reduced
        params.CO         = [3.5, 6.0];
        params.SpO2       = [94,  99];
        params.HRV_sdnn   = [80,  200];   % very high — chaotic rhythm
        params.SVR        = [900, 1300];
        params.label      = 1;

    case 'bradycardia'
        params.HR         = [30,  59];    % abnormally slow
        params.SBP        = [85,  115];
        params.DBP        = [55,  75];
        params.EF         = [50,  70];
        params.CO         = [2.5, 4.5];   % low output due to slow HR
        params.SpO2       = [93,  98];
        params.HRV_sdnn   = [5,   30];    % low variability
        params.SVR        = [1000,1400];
        params.label      = 2;

    case 'tachycardia'
        params.HR         = [101, 200];   % fast
        params.SBP        = [110, 150];
        params.DBP        = [70,  100];
        params.EF         = [45,  65];
        params.CO         = [4.0, 8.0];
        params.SpO2       = [94,  99];
        params.HRV_sdnn   = [2,   20];    % very low — clock-like fast beat
        params.SVR        = [700, 1100];
        params.label      = 3;

    case 'heart_failure'
        params.HR         = [80,  130];   % compensatory tachycardia
        params.SBP        = [85,  120];   % low — poor pump
        params.DBP        = [55,  80];
        params.EF         = [10,  40];    % hallmark: severely reduced EF
        params.CO         = [1.5, 3.5];   % very low
        params.SpO2       = [88,  96];    % often desaturated
        params.HRV_sdnn   = [5,   35];
        params.SVR        = [1400,2200];  % high — body compensating
        params.label      = 4;

    case 'cad'
        params.HR         = [65,  110];
        params.SBP        = [125, 180];   % often hypertensive
        params.DBP        = [80,  110];
        params.EF         = [35,  55];    % regional wall motion abnormality
        params.CO         = [3.0, 5.5];
        params.SpO2       = [93,  98];
        params.HRV_sdnn   = [15,  50];    % reduced HRV
        params.SVR        = [1200,1800];
        params.label      = 5;

    case 'valve_disorder'
        params.HR         = [70,  120];
        params.SBP        = [90,  160];   % wide pulse pressure in aortic regurg
        params.DBP        = [40,  80];    % low DBP is a valve hallmark
        params.EF         = [30,  65];    % varies by valve and severity
        params.CO         = [2.5, 5.0];
        params.SpO2       = [91,  98];
        params.HRV_sdnn   = [20,  70];
        params.SVR        = [800, 1500];
        params.label      = 6;

    otherwise
        error('Unknown condition: %s', condition);
end
end