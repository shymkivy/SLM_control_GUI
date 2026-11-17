function scan_data = f_sg_stim_scan(app, holo_pointers)
% end of frame scan with simultaneous stimulation in 2 regions of 1 SLM
% uses AI input to turn on AI patterns in real time, (3sm update time)
% assuming stim side of SLM can change without disrupting imaging side
% all patterns are precomputed

scan_data = struct;

session = app.DAQ_session;
daq_info = f_sg_daq_status(app);
ai_pos = daq_info.ai_pos;                    % AI value's place in inputSingleScan (2 with counter + AI)
resetCounters(session);
session.outputSingleScan(0);   % stim marker low at start (as f_sg_stim_scan_custom)
session.outputSingleScan(0);
pause(0.05);

imaging = true;
block_size = 1e3;
stim_times_types = zeros(block_size,2); % should not be more than num scans 
stim_times_types_all = {};
scan_frame = 1;
SLM_stim_type = 1;
n_SLM_stim = 1;


f_SLM_update(app.SLM_ops, holo_pointers{1,SLM_stim_type}); 
pause(0.01)

cont1 = input('Ready to start stim scan with AI input; Press [y] to start:', 's');
if strcmpi(cont1 , 'y')
    tic;
    last_change_time = 0;
    while imaging
        scan1 = inputSingleScan(session);
        stim_type = round(scan1(ai_pos)+1);          % zero volt is default pattern, then limited to 1, 2, 3, 4, 5 patterns for corresponding voltages
        stim_type = min(max(stim_type, 1), size(holo_pointers,2));   % clamp: AI noise / over-range would index out of bounds

        if stim_type~=SLM_stim_type % or change of stim
            f_SLM_update(app.SLM_ops, holo_pointers{scan_frame,stim_type});
            session.outputSingleScan((stim_type>1)*5);   % 1 = blank -> 0 V (as the custom stim version)
            SLM_stim_type = stim_type;
            last_change_time = toc;
            stim_times_types(n_SLM_stim,1) = last_change_time;
            stim_times_types(n_SLM_stim,2) = stim_type;
            n_SLM_stim = n_SLM_stim + 1;
        end

        if n_SLM_stim > block_size
            n_SLM_stim = 1;
            stim_times_types_all = [stim_times_types_all; stim_times_types];
            stim_times_types = zeros(block_size,2);
        end

        if (toc - last_change_time) > 10            % idle since the last stim change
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

    stim_times_types_all = [stim_times_types_all; {stim_times_types}];   % keep the last, partly filled block
    stim_times_types = cat(1,stim_times_types_all{:});
    stim_times_types(~sum(stim_times_types,2),:) = [];
    scan_data.stim_times_types = stim_times_types;

    disp('Done');
else
    disp('Run aborted');
end
end