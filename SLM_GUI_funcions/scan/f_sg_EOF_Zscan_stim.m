function scan_data = f_sg_EOF_Zscan_stim(app, holo_pointers, num_planes_all)
% end of frame scan with simultaneous stimulation in 2 regions of 1 SLM
% uses AI input to turn on AI patterns in real time, (3sm update time)
% assuming stim side of SLM can change without disrupting imaging side
% all patterns are precomputed

session = app.DAQ_session;
daq_info = f_sg_daq_status(app);
ai_pos = daq_info.ai_pos;                    % AI value's place in inputSingleScan (2 with counter + AI)
resetCounters(session);
session.outputSingleScan(0);   % stim marker low at start (as f_sg_EOF_Zscan_stim_custom)
session.outputSingleScan(0);
pause(0.05);

imaging = true;
frame_start_times = zeros(num_planes_all,1);
stim_times_types = zeros(num_planes_all,2); % should not be more than num scans
SLM_frame = 1;
%SLM_stim_type = 0;
n_SLM_stim = 1;
[num_planes, num_stim] = size(holo_pointers);

stim_type_ids = linspace(0, 5, num_stim);
fprintf('\nSTIM IDS (0=BLANK)\n');
for idx = 1:num_stim
    fprintf('(%s): %.3f\n', string([idx-1, stim_type_ids(idx)]));
end
tic;

scan1 = inputSingleScan(session);
stim_type = min(max(round(scan1(ai_pos)/5*(num_stim-1)) + 1, 1), num_stim); % 1 = blank (0 V); clamped
f_SLM_update(app.SLM_ops, holo_pointers{1,stim_type}); 
SLM_stim_type = stim_type;                     % shown now: no second upload / log row at Ready (as _custom, 12-01)
session.outputSingleScan((stim_type>1)*5);     % stim marker matches what is shown from the start
pause(0.01)
frame_start_times(1) = toc;


disp('Ready to start imaging');
while imaging
    scan1 = inputSingleScan(session);
    scan_frame = scan1(1)+1;
    stim_type = min(max(round(scan1(ai_pos)/5*(num_stim-1)) + 1, 1), num_stim);   % 1 = blank (0 V); clamped
    if scan_frame > SLM_frame  % if new frame
        f_SLM_update(app.SLM_ops, holo_pointers{rem(scan_frame-1,num_planes)+1,stim_type});
        frame_start_times(scan_frame) = toc;
        if stim_type~=SLM_stim_type % or change of stim
            session.outputSingleScan((stim_type>1)*5);   % stim marker also on frame-edge changes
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
        session.outputSingleScan((stim_type>1)*5);       % 1 = blank -> 0 V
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
session.outputSingleScan(0);   % stim marker low at end
stim_times_types(~sum(stim_times_types,2),:) = [];
scan_data.frame_start_times = frame_start_times;
% EOFs missed (counter jumped): that frame kept the previous hologram, then back in sync; up to the last frame reached
scan_data.frames_missed = sum(frame_start_times(2:SLM_frame) == 0);
fprintf('Frames missed (EOF counter jumped): %d\n', scan_data.frames_missed);
scan_data.stim_times_types = stim_times_types;

disp('Done');
end
