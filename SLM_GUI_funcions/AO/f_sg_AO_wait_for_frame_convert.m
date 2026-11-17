function num_frames = f_sg_AO_wait_for_frame_convert(path1, num_scans_done, stop_button)
% wait until path1 holds num_scans_done tif files; no timeout, but says what it is waiting for
% stop_button (optional, e.g. app.StartoptimizationButton): released -> stop, as the scans' abort

if ~exist('stop_button', 'var')
    stop_button = [];
end
num_frames = 0;
t_msg = tic;
while num_frames < num_scans_done
    files1 = dir([path1 '\' '*tif']);
    fnames = {files1.name}';
    num_frames = numel(fnames);
    pause(0.005)                                    % also lets a button click through
    if num_frames < num_scans_done && toc(t_msg) > 5
        fprintf('Waiting for frame %d of %d in %s (missed trigger?); release the button to stop\n', ...
            num_frames+1, num_scans_done, path1);
        t_msg = tic;
    end
    if ~isempty(stop_button) && ~stop_button.Value
        error('Stopped by user while waiting for frame %d of %d in %s', num_frames+1, num_scans_done, path1);
    end
end

end
