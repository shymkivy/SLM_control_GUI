function [ok, daq_info] = f_sg_daq_require(app, needs, what)
% checks that the DAQ has the channels a scan needs; no fallback: if one is missing, says which and
% returns ok = false (the caller does not start)
%   needs: cell of 'ctr' (counter, microscope EOF), 'ai' (stim voltage), 'ao' (stim marker / trigger)
%   what:  name of the scan, for the message

daq_info = f_sg_daq_status(app);
missing = {};
for n = 1:numel(needs)
    switch needs{n}
        case 'ctr'
            if ~daq_info.has_ctr; missing{end+1} = [daq_info.ctr_id ' (counter, microscope EOF)']; end %#ok<AGROW>
        case 'ai'
            if ~daq_info.has_ai; missing{end+1} = [daq_info.ai_id ' (stim voltage)']; end %#ok<AGROW>
        case 'ao'
            if ~daq_info.has_ao; missing{end+1} = [daq_info.ao_id ' (stim marker / trigger out)']; end %#ok<AGROW>
        otherwise
            error('unknown DAQ need ''%s''', needs{n});
    end
end
ok = isempty(missing);
if ~ok
    fprintf('%s not started: needs DAQ %s. DAQ has: %s. Initialize the DAQ with those channels.\n', ...
        what, strjoin(missing, ', '), daq_info.desc);
end
end
