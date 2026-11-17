function [latency, n_resend] = f_sg_scan_triggered_frame(session, delay, use_counter, trig)
% sends a trigger to the microscope for one (averaged) frame, then waits the post scan delay
% use_counter: also wait for the frame's EOFs on the DAQ counter
%   trig.miss_timeout_s (Trigger timeout field): no EOF this long after the trigger ->
%     0 (default): never resend, print every 5 s and keep waiting (long frames are safe)
%     > 0: the trigger was missed, resend (max trig.max_resends, then error)
%   EOFs stop mid-frame -> error after miss_timeout_s (> 0), or keep waiting with a message (0)
%   more EOFs than trig.frames_per_trigger -> error (frames would no longer match patterns)
% frames_per_trigger = 0 (default): EOFs per trigger unknown -> wait for the first EOF only,
% no extra-EOF check
% latency = trigger (last one sent) -> first EOF in s (NaN without counter); n_resend = resends

if ~exist('trig', 'var') || isempty(trig)
    trig = struct();
end
miss_timeout = f_trig_param(trig, 'miss_timeout_s', 0);
max_resends = f_trig_param(trig, 'max_resends', 5);
frames_per_trigger = f_trig_param(trig, 'frames_per_trigger', 0);
stop_btn = f_trig_param(trig, 'stop_button', []);   % state button released -> stop the EOF wait
wait_eofs = max(frames_per_trigger, 1);
latency = NaN;
n_resend = 0;

% trig.cable_check_path: a new frame file but no EOF -> the EOF cable is not connected
cable_path = f_trig_param(trig, 'cable_check_path', '');
if use_counter
    scan1 = inputSingleScan(session);
    trig_num = scan1(1);
    if ~isempty(cable_path)
        n_files0 = numel(dir([cable_path '\' '*tif']));
    end
end
f_send_trigger(session);
t_trig = tic;
t_first = tic;                                          % first trigger (resends reset t_trig)

if use_counter
    trig_num2 = trig_num;
    t_last = tic;                                       % since the trigger or the last EOF
    t_msg = tic;
    t_cable = tic;
    t_stop = tic;
    while trig_num2 < trig_num + wait_eofs
        pause(0.001);
        if ~isempty(stop_btn) && toc(t_stop) > 1          % as the scans: pause lets the click through
            pause(0.0001);
            if ~stop_btn.Value
                error('Stopped by user (waiting for the EOF of the triggered frame)');
            end
            t_stop = tic;
        end
        if ~isempty(cable_path) && trig_num2 == trig_num && toc(t_first) > 1 && toc(t_cable) > 0.5
            t_cable = tic;
            if numel(dir([cable_path '\' '*tif'])) > n_files0
                error(['Frames arrive but no EOFs on the DAQ counter: the microscope EOF cable is not ' ...
                    'connected (or wrong counter channel). Connect it, or use Scan type ''Per frame trigger (no counter)'' (post scan delay only)']);
            end
        end
        scan1 = inputSingleScan(session);
        if scan1(1) ~= trig_num2
            if trig_num2 == trig_num
                latency = toc(t_trig);
            end
            trig_num2 = scan1(1);
            t_last = tic;
        elseif miss_timeout > 0 && toc(t_last) > miss_timeout
            if trig_num2 > trig_num
                error('Microscope stopped mid-frame: %d of %d EOFs after the trigger', trig_num2 - trig_num, wait_eofs);
            end
            n_resend = n_resend + 1;
            if n_resend > max_resends
                if ~isempty(cable_path)                     % frames may still be converting
                    pause(2);
                    if numel(dir([cable_path '\' '*tif'])) > n_files0
                        error(['Frames arrive but no EOFs on the DAQ counter: the microscope EOF cable is not ' ...
                            'connected (or wrong counter channel). Connect it, or use Scan type ''Per frame trigger (no counter)'' (post scan delay only)']);
                    end
                end
                error('Microscope not responding to triggers (%d resends); check the trigger wiring / PrairieView', max_resends);
            end
            fprintf('Missed trigger, resending (%d/%d); can increase "post scan delay" or "Trigger timeout"\n', n_resend, max_resends);
            f_send_trigger(session);
            t_trig = tic;
            t_last = tic;
        elseif miss_timeout == 0 && toc(t_msg) > 5
            fprintf('No EOF %.0f s after the trigger (%d of %d EOFs; missed trigger or EOF cable?), still waiting; Trigger timeout > 0 resends\n', ...
                toc(t_last), trig_num2 - trig_num, wait_eofs);
            t_msg = tic;
        end
    end
end

%prairie needs delay to get ready for triggered frame
pause(delay);

if use_counter && frames_per_trigger > 0
    scan1 = inputSingleScan(session);
    if scan1(1) > trig_num + frames_per_trigger
        error('%d extra EOF(s) after a trigger (expected %d): frames would no longer match patterns', ...
            scan1(1) - trig_num - frames_per_trigger, frames_per_trigger);
    end
end

end

function f_send_trigger(session)
session.outputSingleScan(5);
session.outputSingleScan(5);
pause(0.002);
session.outputSingleScan(0);
session.outputSingleScan(0);
end

function v = f_trig_param(trig, name, default)
% default = no automatic resend, as before these settings
if isfield(trig, name)
    v = trig.(name);
else
    v = default;
end
end
