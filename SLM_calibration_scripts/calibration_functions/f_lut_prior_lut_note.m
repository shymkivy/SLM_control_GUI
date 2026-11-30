function f_lut_prior_lut_note(lut_corr, run_lut, prior_name)
% a secondary correction needs the prior's global LUT = the run's. The prior's recorded fname_lut is only
% reliable in files from the current s23 (older ones hold the data file name), so a mismatch is a note, not a stop
if isfield(lut_corr, 'fname_lut') && ischar(lut_corr.fname_lut) && ...
        any(endsWith(lut_corr.fname_lut, {'.lut', '.txt'}, 'IgnoreCase', true)) && ~strcmpi(lut_corr.fname_lut, run_lut)
    fprintf(['NOTE: prior correction %s records global LUT %s, this run uses %s: a secondary correction needs the same ' ...
        'global LUT (check the prior; older files may record it wrongly)\n'], prior_name, lut_corr.fname_lut, run_lut);
end
end
