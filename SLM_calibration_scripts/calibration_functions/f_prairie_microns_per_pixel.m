function [mpp, zoom] = f_prairie_microns_per_pixel(acq_folder)
% pixel size [x y] (um) and optical zoom of a PrairieView acquisition, from its .xml (micronsPerPixel,
% opticalZoom): the real values, whatever the objective / scan path / zoom (psf_analyze)
x = dir(fullfile(acq_folder, '*.xml'));
x = x(~contains({x.name}, {'VoltageRecording', 'VoltageOutput'}, 'IgnoreCase', true));
if isempty(x)
    error('No PrairieView .xml in %s: the pixel size can''t be read', acq_folder);
end
txt = fileread(fullfile(acq_folder, x(1).name));
tx = regexp(txt, 'key="micronsPerPixel">\s*<IndexedValue index="XAxis" value="([0-9.eE+-]+)"', 'tokens', 'once');
ty = regexp(txt, 'key="micronsPerPixel">.*?<IndexedValue index="YAxis" value="([0-9.eE+-]+)"', 'tokens', 'once');
if isempty(tx) || isempty(ty)
    error('No micronsPerPixel in %s', fullfile(acq_folder, x(1).name));
end
mpp = [str2double(tx{1}), str2double(ty{1})];
tz = regexp(txt, 'key="opticalZoom" value="([0-9.eE+-]+)"', 'tokens', 'once');
zoom = NaN;
if ~isempty(tz); zoom = str2double(tz{1}); end
end
