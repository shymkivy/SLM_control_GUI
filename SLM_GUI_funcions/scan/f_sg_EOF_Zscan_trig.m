function scan_data  = f_sg_EOF_Zscan_trig(app, holo_pointers, num_planes_all, use_counter)
% end of frame scan, EOF trigger sent to the SLM trigger input ('Trigger to SLM')
% the next plane is preloaded (armed) and the SLM flips on the trigger by itself
% use_counter = 1 ('Trigger to both'): EOF also goes to the DAQ counter; every flip is
% checked against it
% a fault (missed/extra trigger, SDK return code) stops the scan with a message; the data so
% far is returned for the caller to save, the reason in scan_data.stop_reason ('' = finished)
% UNTESTED on the rig (SLM_GUI_python/tests/rig/slm_trigger_check.py checks the SDK behaviour)
% ImageWriteComplete: 0 = shown (flipped), -1 = timed out

if ~exist('use_counter', 'var') || isempty(use_counter)
    use_counter = 0;
end

disp('Trigger to SLM modes are UNTESTED on the rig');
sdk = app.SLM_ops.sdkObj;
if use_counter
    session = app.DAQ_session;
    resetCounters(session);
end
pause(0.05);

num_planes = numel(holo_pointers);
frame_start_times = zeros(num_planes_all+1,1);  % frame k shown from frame_start_times(k)
wait_ms = 100;                                  % Stop is checked between waits
trig_off = onCleanup(@() f_trig_off(sdk));      % trigger off however the scan ends
stop_reason = '';
n_flip = 0;

tic;
% frame 1 without trigger; it must be shown before the trigger is armed
f_SLM_update(app.SLM_ops, holo_pointers{1});
write_complete = sdk.image_write_complete();
if write_complete ~= 0
    stop_reason = sprintf('first SLM upload did not complete (ImageWriteComplete %d)', write_complete);
    fprintf('Scan not started: %s\n', stop_reason);
else
    frame_start_times(1) = toc;
    % frame 2 armed, flips on the first EOF
    sdk.wait_For_Trigger = 1;
    f_SLM_update(app.SLM_ops, holo_pointers{rem(1,num_planes)+1});
    disp('Ready to start imaging');
end
started = isempty(stop_reason);

while started && n_flip < num_planes_all
    write_complete = sdk.image_write_complete(wait_ms);
    if write_complete == 0
        n_flip = n_flip + 1;
        frame_start_times(n_flip+1) = toc;
        if use_counter
            scan1 = inputSingleScan(session);
            if scan1(1) ~= n_flip
                stop_reason = sprintf('EOF counter %d ~= SLM flips %d (missed or extra trigger)', scan1(1), n_flip);
                break;
            end
        end
        if n_flip < num_planes_all      % nothing armed past the last frame
            f_SLM_update(app.SLM_ops, holo_pointers{rem(n_flip+1,num_planes)+1});
        end
    elseif write_complete == -1
        pause(0.0001);
        if ~app.InitializeimagingButton.Value
            stop_reason = 'aborted';
            break;
        end
    else
        stop_reason = sprintf('ImageWriteComplete returned unexpected code %d', write_complete);
        break;
    end
end
if started && ~isempty(stop_reason)
    fprintf('Scan stopped: %s\n', stop_reason);
end

f_trig_off(sdk);        % trigger off before the hold (as Python; onCleanup does it again)
if started
    pause(1);           % hold the last pattern 1 s, as every scan loop (12-09)
end
if use_counter
    resetCounters(session);
end
if started
    scan_data.frame_start_times = frame_start_times(1:n_flip+1);
else
    scan_data.frame_start_times = [];
end
scan_data.scans_per_frame = 1;
scan_data.num_planes_all = num_planes_all;
scan_data.use_counter = use_counter;
scan_data.stop_reason = stop_reason;

disp('Done');
end

function f_trig_off(sdk)
sdk.wait_For_Trigger = 0;
end
