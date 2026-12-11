function ok = f_sg_gh_custom_phase_load(app)
% loads a full-SLM phase image (uint8 0-255, or radians) into the Gen hologram preview
% any problem: an alert and nothing is loaded (the previous preview stays); ok = 0 (12-09: Upload stops then)

ok = 0;
[fpath, fname, ext] = fileparts(app.ImagepathEditField.Value);

if strcmpi(ext, '.mat')
    im_data = load([fpath '\' fname ext]);
    fieldnames1 = fieldnames(im_data);
    im = im_data.(fieldnames1{1});
else
    try
        im = imread([fpath '\' fname ext]);
    catch
        uialert(app.UIFigure, 'File needs to be either mat or some image format readable by imread()','Error');
        return;
    end
end

if strcmpi(app.PhaseformatDropDown.Value, 'Preprocessed to uint8')
    if ~strcmpi(class(im), 'uint8')
        uialert(app.UIFigure, sprintf('Preprocessed image must be uint8 format (this one is %s)', class(im)),'Error');
        return;
    end
    im2 = double(mod(im, 256))/256*2*pi;
    holo_image = exp(1i*(im2-pi));
elseif strcmpi(app.PhaseformatDropDown.Value, 'Radians')
    holo_image = exp(1i*(double(im)-pi));       % double: integer images can't be complex
end

H = app.SLM_ops.sdkObj.height;
W = app.SLM_ops.sdkObj.width;
if ~isequal(size(holo_image), [H W])            % also catches RGB (H x W x 3)
    uialert(app.UIFigure, sprintf('Image size must be %d x %d (this one is %s)', H, W, mat2str(size(holo_image))),'Error');
    return;
end

app.SLM_phase_plot.CData = angle(holo_image)+pi; % in 0-2pi format
app.SLM_gh_phase_preview = angle(holo_image); % complex format
ok = 1;

end
