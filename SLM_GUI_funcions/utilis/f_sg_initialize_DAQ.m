function f_sg_initialize_DAQ(app)
% NI DAQ: counter (microscope EOF), AI (stim voltage), AO (stim marker / microscope trigger)
% interface: ops.NI_DAQ_interface 'auto' (default: daq("ni") on R2020a+, else daq.createSession),
% 'session' or 'daq'; app.DAQ_session is an f_sg_DaqIF either way, so the scans don't change

try
    app.InitializeDAQLamp.Color = [0.8 0.8 0.8];
    kind = f_daq_interface(app);
    if strcmp(kind, 'daq')
        h = daq('ni');
    else
        h = daq.createSession('ni');
    end
    app.DAQ_session = f_sg_DaqIF(kind, h);
    dev = app.NIDAQdeviceEditField.Value;

    chan_made = false(3,1);

    % Setup counter (first, so it is inputSingleScan value 1)
    counter_id = sprintf('ctr%d', app.DAQcounterchannelEditField.Value);
    try
        if strcmp(kind, 'daq')
            addinput(h, dev, counter_id, 'EdgeCount');
        else
            h.addCounterInputChannel(dev, counter_id, 'EdgeCount');
        end
        resetCounters(app.DAQ_session);
        chan_made(1) = 1;
    catch err
        fprintf('DAQ: no %s channel in %s (%s)\n', counter_id, dev, err.message)
    end

    % setup AI
    ai_id = sprintf('ai%d', app.DAQAIchannelEditField.Value);
    try
        if strcmp(kind, 'daq')
            ch = addinput(h, dev, ai_id, 'Voltage');
        else
            ch = h.addAnalogInputChannel(dev, ai_id, 'Voltage');
        end
        ch.TerminalConfig = 'SingleEnded';
        ch.Range = [-10 10];
        app.DAQ_ai_chan = numel(h.Channels);
        chan_made(2) = 1;
    catch err
        fprintf('DAQ: no %s channel in %s (%s)\n', ai_id, dev, err.message)
    end

    % setup frame trigger / stim marker
    ao_id = sprintf('ao%d', app.DAQAOchannelEditField.Value);
    try
        if strcmp(kind, 'daq')
            addoutput(h, dev, ao_id, 'Voltage');
        else
            h.addAnalogOutputChannel(dev, ao_id, 'Voltage');
        end
        chan_made(3) = 1;
    catch err
        fprintf('DAQ: no %s channel in %s (%s)\n', ao_id, dev, err.message)
    end

    if sum(chan_made)
        app.InitializeDAQLamp.Color = [0 1 0];
        daq_info = f_sg_daq_status(app);              % not 'daq': that name is the DAQ package/function
        fprintf('DAQ (%s interface) channels: %s\n', kind, daq_info.desc); % each scan checks the ones it needs (f_sg_daq_require)
    else
        app.InitializeDAQLamp.Color = [0.8 0.8 0.8];
        fprintf('Warning: DAQ not initialized, no channels set up\n');
    end
catch err
    app.InitializeDAQLamp.Color = [0.8 0.8 0.8];
    fprintf('Warning: DAQ not initialized, check connections and DAQ params (%s)\n', err.message);
end

end

function kind = f_daq_interface(app)
% 'auto' -> 'daq' on MATLAB R2020a (9.8) or newer, where daq("ni") exists; else 'session'
kind = 'auto';
if isfield(app.SLM_ops, 'NI_DAQ_interface')
    kind = lower(app.SLM_ops.NI_DAQ_interface);
end
v = sscanf(version, '%d.%d');
has_new = v(1) > 9 || (v(1) == 9 && v(2) >= 8);
switch kind
    case 'auto'
        if has_new; kind = 'daq'; else; kind = 'session'; end
    case 'daq'
        if ~has_new
            error('NI_DAQ_interface ''daq'' needs MATLAB R2020a or newer (this is %s); use ''session'' or ''auto''', version('-release'));
        end
    case 'session'
    otherwise
        error('NI_DAQ_interface must be ''auto'', ''session'' or ''daq'' (got ''%s'')', kind);
end
end
