function side = f_lut_corr_side(lut_corr, fname)
% SLM side a LUT correction was measured on: 'left_half' / 'right_half' / 'full'; '' = unknown.
% From its saved slm_roi (2025+ files), else from 'left_half' / 'right_half' / 'full_slm' in the file name (older files)
side = '';
if isfield(lut_corr, 'ops') && isstruct(lut_corr.ops) && isfield(lut_corr.ops, 'slm_roi') && ~isempty(lut_corr.ops.slm_roi)
    side = lower(lut_corr.ops.slm_roi);
elseif contains(fname, 'right_half', 'IgnoreCase', true)
    side = 'right_half';
elseif contains(fname, 'left_half', 'IgnoreCase', true)
    side = 'left_half';
elseif contains(fname, 'full_slm', 'IgnoreCase', true)
    side = 'full';
end
if strcmp(side, 'full_slm')
    side = 'full';
end
end
