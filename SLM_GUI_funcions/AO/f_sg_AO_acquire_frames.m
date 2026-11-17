function [frames, num_scans_done, ao_temp] = f_sg_AO_acquire_frames(app, ao_temp, holo_frames, num_scans_done)
% shows each SLM frame in holo_frames (full frames after LUT; [] = keep the current SLM image)
% and returns one microscope frame per pattern (H x W x numel(holo_frames), full image)
% ao_temp.acq.scan_type (Scan type dropdown):
%   'Per frame trigger (no counter)'     - 1 trigger per pattern, PrairieView averages, paced by the post scan
%                             delay only (the original scan)
%   'Per frame trigger' - same, and each trigger waits for the frame's EOF on the DAQ
%                             counter (Trigger timeout: 0 = wait, > 0 = resend); the first
%                             trigger of the run checks the EOF cable (frame file but no EOF)
%   'Batch T-series'        - 1 trigger starts a T-series of acq.tseries_frames frames; the SLM
%                             switches every acq.frames_per_pattern EOFs; last frame of each
%                             T-series is padding; batches longer than a T-series are split
%   'Free-running T-series' - one T-series for the whole run, started on the first call; the
%                             SLM switches every frames_per_pattern EOFs
% T-series modes average each pattern's frames after dropping acq.drop_first_frames. All but
% 'Per frame trigger (no counter)' need the DAQ counter (checked in f_sg_AO_scan_optimization). num_scans_done counts patterns + 1 per batch in every mode (refocus /
% corrections schedule); file positions are tracked separately.

acq = ao_temp.acq;
P = numel(holo_frames);
scan_start = num_scans_done + 1;
num_scans_done = num_scans_done + P + 1;
ao_temp.trig.miss_timeout_s = app.TriggertimeoutEditField.Value;   % read live, as the post scan delay
stop_btn = [];                                       % Start optimization (state button): released -> stop waits
if isprop(app, 'StartoptimizationButton'); stop_btn = app.StartoptimizationButton; end
ao_temp.trig.stop_button = stop_btn;

switch acq.scan_type
    case {'Per frame trigger (no counter)', 'Per frame trigger'}     % use_counter: set by the scan type (only the first ignores the counter)
        f_check_count(ao_temp.scan_path, scan_start - 1, 'before the batch');   % frames are matched by position
        lat = nan(P+1, 1);
        n_res = zeros(P+1, 1);
        for n_scan = 1:P
            f_upload(app, ao_temp, holo_frames{n_scan});
            trig = ao_temp.trig;
            if ao_temp.use_counter && ~isfield(acq, 'cable_checked')   % first trigger of the run
                trig.cable_check_path = ao_temp.scan_path;
                acq.cable_checked = 1;
                ao_temp.acq = acq;
            end
            [lat(n_scan), n_res(n_scan)] = f_sg_scan_triggered_frame(app.DAQ_session, app.PostscandelayEditField.Value, ao_temp.use_counter, trig);
        end
        % make extra scan because stupid scanimage
        [lat(P+1), n_res(P+1)] = f_sg_scan_triggered_frame(app.DAQ_session, app.PostscandelayEditField.Value, ao_temp.use_counter, ao_temp.trig);
        if ao_temp.use_counter                      % to choose the Trigger timeout
            fprintf('Batch of %d: longest trigger -> EOF %.3f s, resends %d (Trigger timeout %g s)\n', ...
                P, max(lat), sum(n_res), ao_temp.trig.miss_timeout_s);
        end
        frames = f_sg_AO_load_frames(ao_temp.scan_path, scan_start:(scan_start+P-1), stop_btn);
        pause(0.2);                                 % a late extra frame would land now
        f_check_count(ao_temp.scan_path, num_scans_done, 'after the batch');
        return;
    case {'Batch T-series', 'Free-running T-series'}
        if strcmp(acq.scan_type, 'Free-running T-series') && ~isfield(acq, 'test_tiff_during_tseries')
            % PrairieView converts a T-series to TIFF only when imaging ends; frames have to be read
            % from the RAWDATA file while it is written (raw reader: not written yet)
            error('Free-running T-series needs the PrairieView raw-data reader (TIFFs only appear when imaging ends); use a Per frame trigger type or Batch T-series');
        end
        if ~ao_temp.use_counter
            error('Scan type ''%s'' needs the DAQ counter (EOF) as the first DAQ channel', acq.scan_type);
        end
    otherwise
        error('Unknown scan type ''%s''', acq.scan_type);
end

session = app.DAQ_session;
F = acq.frames_per_pattern;
seq = repelem(1:P, F);                      % pattern shown in each raw frame
R = numel(seq);

if strcmp(acq.scan_type, 'Batch T-series')
    L = acq.tseries_frames;
    if L < 2
        error('tseries_frames must be >= 2 (the last frame of each T-series is padding)');
    end
    n_chunk = ceil(R/(L-1));
    seq_pad = [seq, repmat(seq(end), 1, n_chunk*(L-1) - R)];
    file0 = numel(dir([ao_temp.scan_path '\' '*tif']));
    file_idx = zeros(1, R);
    for n_ch = 1:n_chunk
        ch = seq_pad((n_ch-1)*(L-1) + (1:(L-1)));
        ch = [ch, ch(end)];                 %#ok<AGROW> padding frame
        f_upload(app, ao_temp, holo_frames{ch(1)});
        c0 = f_start_tseries(session, ao_temp.trig);
        f_run_frames(app, ao_temp, holo_frames, ch, c0, ao_temp.trig);
        pause(app.PostscandelayEditField.Value);    % PrairieView re-arm
        scan1 = inputSingleScan(session);
        if scan1(1) ~= c0 + L
            error('T-series gave %d EOFs, expected tseries_frames = %d (set the same number in PrairieView)', scan1(1) - c0, L);
        end
        r = (n_ch-1)*(L-1) + (1:(L-1));
        keep = r <= R;
        file_idx(r(keep)) = file0 + (n_ch-1)*L + find(keep);
    end
else
    if ~isfield(acq, 'c0')                  % first call: start the T-series
        scan1 = inputSingleScan(session);
        pause(0.3);
        scan2 = inputSingleScan(session);
        if scan2(1) ~= scan1(1)             % file count and EOF count would not line up
            error('Free-running T-series: the microscope is already scanning; stop it in PrairieView, then start the optimization');
        end
        acq.file0 = numel(dir([ao_temp.scan_path '\' '*tif']));
        acq.c0 = f_start_tseries(session, ao_temp.trig);
        ao_temp.acq = acq;
    end
    c_sw = f_wait_next_eof(session, ao_temp.trig);      % switch right after an EOF
    f_upload(app, ao_temp, holo_frames{seq(1)});
    f_run_frames(app, ao_temp, holo_frames, seq, c_sw, ao_temp.trig);
    file_idx = acq.file0 + (c_sw + (1:R)) - acq.c0;     % EOF e ends file file0 + e - c0
end

% average each pattern's frames, without the first drop_first_frames after a switch
raw = f_sg_AO_load_frames(ao_temp.scan_path, file_idx, stop_btn);
if strcmp(acq.scan_type, 'Batch T-series')         % exactly this batch's T-series files
    pause(0.2);
    f_check_count(ao_temp.scan_path, file0 + n_chunk*L, 'after the batch');
end
frames = zeros(size(raw,1), size(raw,2), P);
for n_p = 1:P
    idx = find(seq == n_p);
    idx = idx((acq.drop_first_frames+1):end);
    if isempty(idx)
        error('frames_per_pattern (%d) must be larger than drop_first_frames (%d)', F, acq.drop_first_frames);
    end
    frames(:,:,n_p) = mean(raw(:,:,idx), 3);
end

end

function f_check_count(path1, expected, when)
% frames are matched to patterns by file position: one extra file shifts every later frame
files1 = dir([path1 '\' '*tif']);
n = numel(files1);
if n > expected
    error('%d extra frame file(s) in %s %s (expected %d): frames would no longer match patterns', ...
        n - expected, path1, when, expected);
end
end

function f_upload(app, ao_temp, holo)
if ~isempty(holo)
    ao_temp.holo_im_pointer.Value = reshape(holo', [],1);
    f_SLM_update(app.SLM_ops, ao_temp.holo_im_pointer);
    pause(0.005); % wait for SLM to stabilize
end
end

function f_run_frames(app, ao_temp, holo_frames, seq, c0, trig)
% frame r shows seq(r); after EOF r upload seq(r+1). Fail if the GUI misses a switch.
% EOFs stop: Trigger timeout > 0 -> error after it; 0 -> keep waiting with a message every 5 s
session = app.DAQ_session;
miss_timeout = f_param(trig, 'miss_timeout_s', 0);
stop_btn = f_param(trig, 'stop_button', []);
t_last = tic;
t_msg = tic;
t_stop = tic;
c = c0;
for r = 1:numel(seq)
    while c < c0 + r
        if ~isempty(stop_btn) && toc(t_stop) > 1          % as the scans: pause lets the click through
            pause(0.0001);
            if ~stop_btn.Value
                error('Stopped by user (T-series frames)');
            end
            t_stop = tic;
        end
        scan1 = inputSingleScan(session);
        if scan1(1) ~= c
            c = scan1(1);
            t_last = tic;
        elseif miss_timeout > 0 && toc(t_last) > miss_timeout
            error('Microscope stopped: %d of %d frames', c - c0, numel(seq));
        elseif miss_timeout == 0 && toc(t_msg) > 5
            fprintf('No EOF for %.0f s at frame %d of %d (microscope stopped?), still waiting\n', toc(t_last), c - c0, numel(seq));
            t_msg = tic;
        end
    end
    if c > c0 + r
        error('GUI fell behind the microscope at frame %d of %d (SLM switch late)', r, numel(seq));
    end
    if r < numel(seq) && seq(r+1) ~= seq(r)
        f_upload(app, ao_temp, holo_frames{seq(r+1)});
    end
end
end

function c0 = f_start_tseries(session, trig)
% send the start trigger and wait for the first EOF
% Trigger timeout > 0: no EOF within it -> resend (max max_resends, then error); 0: never resend
% returns the counter before the T-series (its first EOF is c0+1)
miss_timeout = f_param(trig, 'miss_timeout_s', 0);
max_resends = f_param(trig, 'max_resends', 5);
stop_btn = f_param(trig, 'stop_button', []);
scan1 = inputSingleScan(session);
c0 = scan1(1);
n_try = 0;
f_send_trigger(session);
t = tic;
t_msg = tic;
t_stop = tic;
while true
    if ~isempty(stop_btn) && toc(t_stop) > 1          % as the scans: pause lets the click through
        pause(0.0001);
        if ~stop_btn.Value
            error('Stopped by user (waiting for the T-series start)');
        end
        t_stop = tic;
    end
    scan1 = inputSingleScan(session);
    if scan1(1) > c0
        return;
    end
    if miss_timeout > 0 && toc(t) > miss_timeout
        n_try = n_try + 1;
        if n_try > max_resends
            error('Microscope not responding to the T-series start trigger (%d resends)', max_resends);
        end
        fprintf('Missed T-series start trigger, resending (%d/%d)\n', n_try, max_resends);
        f_send_trigger(session);
        t = tic;
    elseif miss_timeout == 0 && toc(t_msg) > 5
        fprintf('No EOF %.0f s after the T-series start trigger (missed?), still waiting; Trigger timeout > 0 resends\n', toc(t));
        t_msg = tic;
    end
    pause(0.0005);
end
end

function c = f_wait_next_eof(session, trig)
% Trigger timeout > 0: no EOF within it -> error; 0: keep waiting with a message every 5 s
miss_timeout = f_param(trig, 'miss_timeout_s', 0);
stop_btn = f_param(trig, 'stop_button', []);
scan1 = inputSingleScan(session);
c = scan1(1);
t = tic;
t_msg = tic;
t_stop = tic;
while true
    if ~isempty(stop_btn) && toc(t_stop) > 1          % as the scans: pause lets the click through
        pause(0.0001);
        if ~stop_btn.Value
            error('Stopped by user (waiting for an EOF)');
        end
        t_stop = tic;
    end
    scan1 = inputSingleScan(session);
    if scan1(1) > c
        c = scan1(1);
        return;
    end
    if miss_timeout > 0 && toc(t) > miss_timeout
        error('Free-running T-series: no EOF for %.1f s (T-series stopped?)', miss_timeout);
    elseif miss_timeout == 0 && toc(t_msg) > 5
        fprintf('Free-running T-series: no EOF for %.0f s (T-series stopped?), still waiting\n', toc(t));
        t_msg = tic;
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

function v = f_param(s, name, default)
if isfield(s, name)
    v = s.(name);
else
    v = default;
end
end
