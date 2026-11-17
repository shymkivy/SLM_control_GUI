function daq_info = f_sg_daq_status(app)
% what the initialized DAQ session offers (channel IDs from the GUI's DAQ channel fields):
%   has_ctr  counter (microscope EOF) present; it is added first, so it is always inputSingleScan value 1
%   has_ai   AI present; ai_pos = where its value sits in inputSingleScan's result
%   has_ao   AO present (outputSingleScan: stim marker / microscope trigger)
%   desc     the channels it has, for messages

daq_info = struct('ok', false, 'has_ctr', false, 'has_ai', false, 'has_ao', false, 'ai_pos', 0, ...
    'ctr_id', sprintf('ctr%d', app.DAQcounterchannelEditField.Value), ...
    'ai_id', sprintf('ai%d', app.DAQAIchannelEditField.Value), ...
    'ao_id', sprintf('ao%d', app.DAQAOchannelEditField.Value), 'desc', 'no DAQ');
if isempty(app.DAQ_session) || ~numel(app.DAQ_session.Channels)
    return;
end
n_ch = numel(app.DAQ_session.Channels);
ids = cell(1, n_ch);
for n = 1:n_ch
    ids{n} = app.DAQ_session.Channels(n).ID;
end
daq_info.ok = true;
daq_info.desc = strjoin(ids, ' + ');
in_ids = ids(~strncmpi(ids, 'ao', 2));            % input channels, in inputSingleScan's order
daq_info.has_ctr = ~isempty(in_ids) && strcmpi(in_ids{1}, daq_info.ctr_id);
k = find(strcmpi(in_ids, daq_info.ai_id), 1);
daq_info.has_ai = ~isempty(k);
if daq_info.has_ai
    daq_info.ai_pos = k;
end
daq_info.has_ao = any(strcmpi(ids, daq_info.ao_id));
end
