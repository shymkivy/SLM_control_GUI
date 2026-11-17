function frames = f_sg_AO_load_frames(path1, idx, stop_button)
% loads the tif files at positions idx (name order, as f_sg_AO_get_all_frames) into H x W x numel(idx)
% waits until the file after the last one exists (the last file may still be written)
% stop_button (optional): released while waiting -> stop

if ~exist('stop_button', 'var')
    stop_button = [];
end
f_sg_AO_wait_for_frame_convert(path1, max(idx)+1, stop_button);
files1 = dir([path1 '\' '*tif']);
fnames = {files1.name}';

im1 = imread([path1 '\' fnames{idx(1)}]);
frames = zeros(size(im1,1), size(im1,2), numel(idx));
frames(:,:,1) = im1;
for n_fr = 2:numel(idx)
    frames(:,:,n_fr) = imread([path1 '\' fnames{idx(n_fr)}]);
end

end
