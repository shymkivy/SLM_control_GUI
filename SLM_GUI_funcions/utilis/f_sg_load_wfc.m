function [wfc, wfc_wavelength] = f_sg_load_wfc(ops)
% wavefront correction (WFC) image of the SLM in use: SLM_params WFC_fname in the LUT folder, H x W uint8
% (gray levels at SLM_params WFC_wavelength), or [] if none. The GUI adds it in phase before the LUTs
% (f_sg_get_reg_deets -> WFC_phase, f_sg_lut_apply_reg_corr), so every pattern built includes it

p = ops.SLM_params_use;
wfc = []; wfc_wavelength = [];
if ~isfield(p, 'WFC_fname') || isempty(p.WFC_fname)
    return
end
if ~isfield(p, 'WFC_wavelength') || isempty(p.WFC_wavelength)
    tok = regexp(p.WFC_fname, 'at(\d{3,4})', 'tokens', 'once');     % e.g. slm6714_at1064_75C_WFC.bmp
    if isempty(tok)
        error('SLM_params %s: WFC %s has no "at<nm>" in its name and WFC_wavelength (nm, the wavelength it was measured at) is not set', p.SLM_name, p.WFC_fname);
    end
    p.WFC_wavelength = str2double(tok{1});
end
f = fullfile(ops.lut_dir, p.WFC_fname);
if ~exist(f, 'file')
    error('WFC file not found: %s', f);
end
wfc = imread(f);
if ~isa(wfc, 'uint8') || ~ismatrix(wfc) || ~isequal(size(wfc), [p.height, p.width])
    error('WFC %s must be a %dx%d 8-bit grayscale image (got %s %s)', p.WFC_fname, p.height, p.width, class(wfc), mat2str(size(wfc)));
end
wfc_wavelength = p.WFC_wavelength;
fprintf('WFC: %s (measured at %d nm), added before the LUTs\n', p.WFC_fname, wfc_wavelength);

end
