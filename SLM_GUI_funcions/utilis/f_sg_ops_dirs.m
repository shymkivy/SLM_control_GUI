function ops = f_sg_ops_dirs(ops, keep)
% The folders derived from ops.calibration_dir and ops.save_dir (one place: f_SLM_default_ops and the rig file
% f_SLM_local_ops.m use it). keep: derived fields not to recompute (set explicitly in the rig file).
if nargin < 2
    keep = {};
end
derived = {
    'lut_dir',                      'calibration_dir', '\lut_calibration'
    'xyz_calibration_dir',          'calibration_dir', '\xyz_calibration'
    'AO_correction_dir',            'calibration_dir', '\AO_correction'
    'point_weight_correction_dir',  'calibration_dir', '\point_weight_correction'
    'custom_phase_dir',             'calibration_dir', '\custom_phase'
    'pattern_editor_dir',           'calibration_dir', '\pattern_editor'
    'save_AO_dir',                  'save_dir',        '\AO_outputs'
    'save_patterns_dir',            'save_dir',        '\saved_patterns'
    'save_lut_dir',                 'save_dir',        '\lut_calibration'};
for n = 1:size(derived, 1)
    if ~any(strcmp(derived{n,1}, keep))
        ops.(derived{n,1}) = [ops.(derived{n,2}) derived{n,3}];
    end
end
end
