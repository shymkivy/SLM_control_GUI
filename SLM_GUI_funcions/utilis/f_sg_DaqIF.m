classdef f_sg_DaqIF < handle
    % app.DAQ_session: one NI DAQ object behind the session-interface calls the GUI uses, for either
    %   'session'  daq.createSession (old interface; MATLAB warns it will be removed)
    %   'daq'      daq("ni") (R2020a+)
    % inputSingleScan(s) / s.outputSingleScan(v) / resetCounters(s) / s.Channels(k).ID work the same
    % for both, so the scans need no change. Made by f_sg_initialize_DAQ (ops.NI_DAQ_interface).
    properties
        kind = '';      % 'session' or 'daq'
        h = [];         % the MATLAB DAQ object
    end
    properties (Dependent)
        Channels
    end
    methods
        function obj = f_sg_DaqIF(kind, h)
            obj.kind = kind;
            obj.h = h;
        end
        function ch = get.Channels(obj)
            ch = obj.h.Channels;
        end
        function v = inputSingleScan(obj)
            % one on-demand scan of all input channels, in the order added (counter, AI)
            if strcmp(obj.kind, 'daq')
                v = read(obj.h, "OutputFormat", "Matrix");
            else
                v = inputSingleScan(obj.h);
            end
        end
        function outputSingleScan(obj, v)
            if strcmp(obj.kind, 'daq')
                write(obj.h, v);
            else
                outputSingleScan(obj.h, v);
            end
        end
        function resetCounters(obj)
            if strcmp(obj.kind, 'daq')
                resetcounters(obj.h);
            else
                resetCounters(obj.h);
            end
        end
    end
end
