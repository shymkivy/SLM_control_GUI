%% Time the SLM write and DAQ poll on the rig (open with the GUI running, SLM active, DAQ initialized; press Run)
% Measures what can't be measured offline: how long Write_image takes in the SDK / board, and how long
% one DAQ counter read takes (the scan loop polls it). Nothing is imaged; the SLM shows the current image
% and blank alternately, then the current image again.

n_writes = 200;          % SLM writes to time
n_polls = 2000;          % DAQ reads to time

%% the running GUI
figs = findall(groot, 'Type', 'figure');
app = [];
for k = 1:numel(figs)
    if isprop(figs(k), 'RunningAppInstance') && isa(figs(k).RunningAppInstance, 'SLM_GUI')
        app = figs(k).RunningAppInstance;
    end
end
if isempty(app); error('SLM_GUI is not running'); end
if ~app.SLM_ops.sdkObj.SDK_created; error('Activate the SLM first'); end

%% SLM writes: f_SLM_update (as scans) and the Write_image call alone
ptrs = {app.SLM_image_pointer, app.SLM_blank_pointer};
t_upd = zeros(n_writes, 1); t_dll = zeros(n_writes, 1);
for k = 1:n_writes
    p = ptrs{mod(k,2)+1};
    t0 = tic; f_SLM_update(app.SLM_ops, p); t_upd(k) = toc(t0);
end
for k = 1:n_writes
    p = ptrs{mod(k,2)+1};
    t0 = tic;
    if app.SLM_ops.sdkObj.is_OD; app.SLM_ops.sdkObj.write_image_OD(p); else; app.SLM_ops.sdkObj.write_image(p); end
    t_dll(k) = toc(t0);
end
f_SLM_update(app.SLM_ops, app.SLM_image_pointer);          % leave the current image on
fprintf('SLM %s, %dx%d, WFC %s\n', app.SLM_ops.SLM_type, app.SLM_ops.sdkObj.height, app.SLM_ops.sdkObj.width, ...
    ternary(isempty(app.SLM_ops.sdkObj.WFC_v16), 'off', 'on'));
f_report('f_SLM_update (scan write)', t_upd);
f_report('Write_image call alone', t_dll);

%% DAQ counter poll (the scan loop's inputSingleScan)
if ~isempty(app.DAQ_session)
    t_daq = zeros(n_polls, 1);
    for k = 1:n_polls
        t0 = tic; inputSingleScan(app.DAQ_session); t_daq(k) = toc(t0);
    end
    kind = 'session'; if isa(app.DAQ_session, 'f_sg_DaqIF'); kind = app.DAQ_session.kind; end
    f_report(sprintf('DAQ read (%s interface)', kind), t_daq);
else
    disp('DAQ not initialized: poll not timed');
end

function f_report(name, t)
t = t*1000;
fprintf('%-28s median %6.2f ms | 95%% %6.2f ms | max %6.2f ms (n=%d)\n', name, median(t), prctile(t, 95), max(t), numel(t));
end
function s = ternary(c, a, b)
if c; s = a; else; s = b; end
end
