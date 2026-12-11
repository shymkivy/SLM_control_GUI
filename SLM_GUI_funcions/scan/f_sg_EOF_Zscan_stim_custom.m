function scan_data = f_sg_EOF_Zscan_stim_custom(app, holo_pointers, custom_stim_data, num_planes_all)
% end of frame scan with simultaneous stimulation in 2 regions of 1 SLM
% uses AI input to turn on AI patterns in real time, (3sm update time)
% assuming stim side of SLM can change without disrupting imaging side
% all patterns are precomputed

session = app.DAQ_session;
resetCounters(session);
session.outputSingleScan(0);
session.outputSingleScan(0);
pause(0.05);

imaging = true;
frame_start_times = zeros(num_planes_all+1,1);  % +1: the EOF after the last frame (ends the scan); index 2 read from the start (1 frame)
stim_times_types = zeros(num_planes_all,2); % should not be more than num scans
stim_trace = custom_stim_data.stim_trace;
len_stim_trace = numel(stim_trace);
SLM_frame = 1;
%SLM_stim_type = 0;
n_SLM_stim = 1;
[num_planes, ~] = size(holo_pointers);
tic;

%scan1 = inputSingleScan(session);
%stim_type = round(scan1(2)+1);
%cur_stim_time_ms = 1;
stim_type = 0 + 1;      % start from pattern 0 = blank (as stim-only custom); was stim_trace(1)+1: pattern 1 from Ready if initial delay = 0
f_SLM_update(app.SLM_ops, holo_pointers{1,stim_type});
SLM_stim_type = stim_type;      % shown now: the first loop pass doesn't upload it again or log a blank at Ready
pause(0.01)
frame_start_times(1) = toc;
stim_start = 0;                 % trace time zero = the first EOF seen (frame 2, or later if the first EOF was missed); 0 = not yet

disp('Ready to start imaging');
while imaging
    scan1 = inputSingleScan(session);
    scan_frame = scan1(1)+1;
    if stim_start
        cur_stim_time_ms = round((toc - stim_start)*1000) + 1;   % 1-based, as f_sg_stim_scan_custom
        if cur_stim_time_ms > len_stim_trace
            stim_type = 1;
        else
            stim_type = round(stim_trace(cur_stim_time_ms) + 1);
        end
    end
    %stim_type = round(scan1(2)+1);
    if scan_frame > SLM_frame  % if new frame
        t_eof = toc;            % the EOF seen, before the upload
        f_SLM_update(app.SLM_ops, holo_pointers{rem(scan_frame-1,num_planes)+1,stim_type});
        frame_start_times(scan_frame) = toc;
        if ~stim_start          % first new frame, whichever number: start the stim trace
            stim_start = t_eof; % at the EOF, as Python (12-09; was after this upload: + its 3-10 ms)
            if scan_frame > 2
                fprintf('Custom stim: first EOF missed (counter 0->%d); stim trace started at frame %d\n', scan_frame-1, scan_frame);
            end
        end
        if stim_type~=SLM_stim_type % or change of stim
            session.outputSingleScan((stim_type>1)*5);
            session.outputSingleScan((stim_type>1)*5);
            SLM_stim_type = stim_type;
            stim_times_types(n_SLM_stim,1) = frame_start_times(scan_frame);
            stim_times_types(n_SLM_stim,2) = stim_type;
            n_SLM_stim = n_SLM_stim + 1;
        end
        SLM_frame = scan_frame;
        if scan_frame > num_planes_all
            imaging = 0;
        end
    elseif stim_type~=SLM_stim_type % or change of stim
        f_SLM_update(app.SLM_ops, holo_pointers{rem(scan_frame-1,num_planes)+1,stim_type});
        session.outputSingleScan((stim_type>1)*5);
        session.outputSingleScan((stim_type>1)*5);
        SLM_stim_type = stim_type;
        stim_times_types(n_SLM_stim,1) = toc;
        stim_times_types(n_SLM_stim,2) = stim_type;
        n_SLM_stim = n_SLM_stim + 1;
    end
    
    if (toc -  frame_start_times(scan_frame)) > 5
        pause(0.0001);
        if ~app.InitializeimagingButton.Value
            imaging = 0;
            disp('Aborted run');
        end
    end
end

pause(1);
resetCounters(session);
session.outputSingleScan(0);
stim_times_types(~sum(stim_times_types,2),:) = [];
scan_data.frame_start_times = frame_start_times;
% EOFs missed (counter jumped): that frame kept the previous hologram, then back in sync; up to the last frame reached
scan_data.frames_missed = sum(frame_start_times(2:SLM_frame) == 0);
fprintf('Frames missed (EOF counter jumped): %d\n', scan_data.frames_missed);
scan_data.stim_times_types = stim_times_types;
scan_data.custom_stim_data = custom_stim_data;
scan_data.custom_stim_start = stim_start;

disp('Done');
end
