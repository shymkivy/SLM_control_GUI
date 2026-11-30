function scan_data  = f_sg_EOF_Zscan(app, holo_pointers, num_planes_all, scans_per_frame, stop_button)
% end of frame scan, triggers sent to gui
% each pattern is held for scans_per_frame EOFs; stop_button released = abort
% (default: Initialize imaging button)

if ~exist('scans_per_frame', 'var') || isempty(scans_per_frame)
    scans_per_frame = 1;
end
if ~exist('stop_button', 'var') || isempty(stop_button)
    stop_button = app.InitializeimagingButton;
end

session = app.DAQ_session;
resetCounters(session);
pause(0.05);

imaging = true;
frame_start_times = zeros(num_planes_all,1);
SLM_frame = 1;
num_planes = numel(holo_pointers);
tic;

f_SLM_update(app.SLM_ops, holo_pointers{1});
pause(0.01);
frame_start_times(1) = toc;
last_time = frame_start_times(1);

disp('Ready to start imaging');
while imaging
    scan1 = inputSingleScan(session);
    scan_frame = scan1(1)+1;
    if scan_frame > SLM_frame*scans_per_frame
        SLM_frame = floor((scan_frame-1)/scans_per_frame)+1;
        f_SLM_update(app.SLM_ops, holo_pointers{rem(SLM_frame-1,num_planes)+1});
        frame_start_times(SLM_frame) = toc;
        last_time = frame_start_times(SLM_frame);
        if SLM_frame > num_planes_all
            imaging = 0;
        end
    end

    if (toc - last_time) > 1
        pause(0.0001);
        if ~stop_button.Value
            imaging = 0;
            disp('Aborted run');
        end
    end
end

pause(1);
resetCounters(session);
scan_data.frame_start_times = frame_start_times;
% EOFs missed (counter jumped): that frame kept the previous hologram, then back in sync; up to the last frame reached
scan_data.frames_missed = sum(frame_start_times(2:SLM_frame) == 0);
fprintf('Frames missed (EOF counter jumped): %d\n', scan_data.frames_missed);
scan_data.scans_per_frame = scans_per_frame;
scan_data.num_planes_all = num_planes_all;

disp('Done');
end
