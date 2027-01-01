classdef template_sdk < handle
% TEMPLATE: an SLM SDK class (12-31). To add an SDK version (e.g. '4870'):
%   1. copy this file to sdk4870.m in this folder and rename the class (classdef sdk4870) and its constructor;
%   2. fill in the marked VENDOR CALLs (sdk4857.m is a complete example: Meadowlark Blink, calllib);
%   3. set SDK_ver = '4870' for the SLM in f_SLM_default_ops.m (SLM_params) or the rig's f_SLM_local_ops.m.
% Nothing else changes: f_sg_make_sdk_obj creates sdk<SDK_ver> by name (f_SLM_initialize, f_sg_params_SLM_type).
% An ImageGen for the same version (Meadowlark GS, Generate Hologram patterns) is likewise imGen<ver>.m
% (imGen4857.m), picked by imageGen_ver.
% The properties and methods below are the ones the GUI uses (write, trigger, LUT, WFC, close): keep their names.
    properties
        is_OD = 0;                  % OverDrive SLM (write_image_OD, regional init LUT)
        SLM_SDK_dir = '';
        bit_depth = 8;
        wait_For_Trigger = 0;       % 1: the next write waits for the SLM's external trigger (scan 'Trigger to SLM')
        external_Pulse = 0;         % 1: the controller sends a trigger-out pulse with each write
        timeout_ms = 5000;
        WFC_im = [];                % H x W uint8 wavefront correction (set -> WFC_v16), added by add_WFC
        WFC_v16 = [];
        WCF_add_on_update = 1;
        init_lut_fpath = '';        % OverDrive: the regional init LUT
        lut_path = '';              % the LUT file (SLM_params lut_dir \ lut_fname)
        SDK_created = 0;            % 1 once init() opened the SLM (the GUI checks it before writing)
        board_number;
        height;
        width;
        val_complete;               % the last SDK return code
    end
    methods
        function ops = template_sdk(SLM_ops)
            % SLM_ops: the SLM's SLM_params entry (SLM_SDK_dir, lut_dir, lut_fname, height, width, bit_depth, is_OD)
            if ~isfield(SLM_ops, 'SLM_SDK_dir') || isempty(SLM_ops.SLM_SDK_dir)
                error('Add proper "SLM_SDK_dir" field to ops');
            end
            ops.SLM_SDK_dir = SLM_ops.SLM_SDK_dir;
            ops.is_OD = SLM_ops.is_OD;
            ops.lut_path = [SLM_ops.lut_dir '\' SLM_ops.lut_fname];
            ops.height = SLM_ops.height;
            ops.width = SLM_ops.width;
            ops.bit_depth = SLM_ops.bit_depth;
        end
        function obj = init(obj)
            % VENDOR CALL: load the vendor DLL (loadlibrary) and open the SLM; set SDK_created = 1 on success
            obj.board_number = 1;
            obj.SDK_created = 1;
            obj.load_lut();
        end
        function write_image(ops, image_pointer) %#ok<INUSD> (a stub: the vendor call uses it)
            % image_pointer: libpointer('uint8Ptr', H*W gray levels, row-major); honour wait_For_Trigger,
            % external_Pulse. VENDOR CALL, e.g. ops.val_complete = calllib('vendor', 'Write_image', ...)
            ops.val_complete = 0;
        end
        function write_image_OD(ops, image_pointer) %#ok<INUSD>
            % OverDrive SLMs only; else leave as an error
            error('%s: not an OverDrive SDK', class(ops));
        end
        function write_complete = image_write_complete(ops, timeout_ms) %#ok<INUSD>
            % wait until the last image is shown (trigger on: until the trigger flips it): 0 = shown, -1 = timed out
            if nargin < 2
                timeout_ms = ops.timeout_ms; %#ok<NASGU>
            end
            write_complete = 0;     % VENDOR CALL, e.g. calllib('vendor', 'ImageWriteComplete', ops.board_number, timeout_ms)
            ops.val_complete = write_complete;
        end
        function load_lut(ops)
            % VENDOR CALL: load ops.lut_path (OverDrive: ops.init_lut_fpath)
            if ops.SDK_created
                fprintf('Uploading lut %s\n', ops.lut_path);
            end
        end
        function load_linear_lut(ops) %#ok<MANU>
            % VENDOR CALL: a linear LUT, if the SDK has one
        end
        function close(ops)
            % VENDOR CALL: close the SLM and unloadlibrary; must be safe to call twice
            ops.SDK_created = 0;
        end
        function pointer = add_WFC(ops, pointer)
            % the WFC added in gray levels, mod 256 (copied from sdk4857.m; vendor-independent)
            if ~isempty(ops.WFC_v16)
                pointer = libpointer('uint8Ptr', uint8(bitand(uint16(pointer.Value) + ops.WFC_v16, 255)));
            end
        end
        function set.WFC_im(ops, im)
            if isempty(im)
                ops.WFC_im = []; ops.WFC_v16 = [];
                return
            end
            if ~isa(im, 'uint8') || ~ismatrix(im) || (~isempty(ops.height) && ~isequal(size(im), [ops.height, ops.width]))
                error('WFC image must be %dx%d uint8 grayscale (got %s %s)', ops.height, ops.width, class(im), mat2str(size(im)));
            end
            ops.WFC_im = im;
            ops.WFC_v16 = uint16(reshape(im', [], 1));
        end
    end
end
