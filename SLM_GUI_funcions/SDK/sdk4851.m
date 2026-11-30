classdef sdk4851 < handle
    properties
        varsion = '4851'
        is_OD = 0;

        SLM_SDK_dir = '';
        bit_depth = 12; % 512 is 8, 1920 is 12
        num_boards_found = 0;   % plain values; Create_SDK pointers are local to init()
        constructed_okay = 0;
        is_nematic_type = 1;
        RAM_write_enable = 1;
        max_transients = 10; % this is specific to ODP slms (512)
        wait_For_Trigger = 0; % This feature is user-settable; use 1 for 'on' or 0 for 'off'
        external_Pulse = 0; % same as output_pulse_image_flip?
        timeout_ms = 5000;
        flip_immediate = 0;
        output_pulse_image_refresh = 0;
        true_frames = 3;
        use_GPU = 0;    % this is specific to ODP slms (512)
        WFC_im = [];                % H x W uint8 wavefront correction (set -> WFC_v16 precomputed)
        WFC_v16 = [];               % WFC in Write_image pixel order, uint16: per write only add + wrap
        WCF_add_on_update = 1;      % alternative to add on pattern generation step, before lut

        init_lut_fpath = ''; % '' -> NULL for new bns, only important for old
        lut_path = '';

        SDK_created = 0;
        board_number;
        height;
        width;

        val_complete;
    end
    methods
        function ops = sdk4851(SLM_ops)
            if ~isfield(SLM_ops, 'SLM_SDK_dir') || isempty(SLM_ops.SLM_SDK_dir)
                error('Add proper "SLM_SDK_dir" field to ops');
            end

            ops.SLM_SDK_dir = SLM_ops.SLM_SDK_dir;
            ops.is_OD = SLM_ops.is_OD;

            if ops.is_OD
                ops.use_GPU = 1;    % this is specific to ODP slms (512) (and imagegen)
            end

            if ops.is_OD
                if ~isfield(SLM_ops, 'init_lut_fname') || ~exist([SLM_ops.lut_dir, '\', SLM_ops.init_lut_fname], 'file')   % use linear if not specified
                    error('Overdrive SLM requires regional lut for initialization under "init_lut_fname" param')
                else
                    ops.init_lut_fpath = [SLM_ops.lut_dir, '\', SLM_ops.init_lut_fname];
                end
            else
                ops.lut_path = [SLM_ops.lut_dir '\' SLM_ops.lut_fname];
                if ~exist(ops.lut_path, 'file')
                    error('Lut file "lut_fname" missing from: %s', ops.lut_path);
                end
            end
            
            ops.height = SLM_ops.height;
            ops.width = SLM_ops.width;
            ops.bit_depth = SLM_ops.bit_depth;

            % the WFC (SLM_params WFC_fname) is added by the GUI in phase before the LUTs (f_sg_load_wfc,
            % f_sg_lut_apply_reg_corr), so it is in every pattern built; not loaded here, or it would be added twice

        end
        %%
        function obj = init(obj)
            disp("Initializing SLM SDK 4851");

            if ~libisloaded('Blink_C_wrapper')
                loadlibrary([obj.SLM_SDK_dir, '\Blink_C_wrapper.dll'], [obj.SLM_SDK_dir, '\Blink_C_wrapper.h']); % [not_found,warn] = 
            end

            %% - create SDK (pointers local so the object holds only plain data)
            p_boards = libpointer('uint32Ptr', 0);
            p_ok = libpointer('int32Ptr', 0);
            if isempty(obj.init_lut_fpath)
                p_lut = libpointer('string');
            else
                p_lut = obj.init_lut_fpath;
            end
            calllib('Blink_C_wrapper', 'Create_SDK', obj.bit_depth, p_boards,...
                p_ok, obj.is_nematic_type, obj.RAM_write_enable,...
                obj.use_GPU, obj.max_transients, p_lut);
            obj.num_boards_found = double(p_boards.Value);
            obj.constructed_okay = double(p_ok.Value);

            % Convention follows that of C function return values: 0 is success, nonzero integer is an error
            % 4.851 has no simulation mode; Get_last_error_message AVs after a failed Create_SDK (no SLM), so not called
            obj.SDK_created = double(obj.constructed_okay == 1);
            
            if obj.SDK_created
                obj.board_number = 1;
                disp('Blink SDK was successfully constructed');
                fprintf('Found %u SLM controller(s)\n', obj.num_boards_found);
                
                %obj.height = calllib('Blink_C_wrapper', 'Get_image_height', obj.board_number);
                %obj.width = calllib('Blink_C_wrapper', 'Get_image_width', obj.board_number);
                
                if obj.is_OD        % OverDrive Plus only (Meadowlark ODP examples); was height == 512
                    % Turn the SLM power on
                    calllib('Blink_C_wrapper', 'SLM_power', 1);
                    calllib('Blink_C_wrapper', 'Set_true_frames', obj.true_frames);
                end
            
                if obj.is_OD
                    % A linear LUT must be loaded to the controller for OverDrive Plus
                    calllib('Blink_C_wrapper', 'Load_linear_LUT', obj.board_number);
                else
                    % load a LUT 
                    calllib('Blink_C_wrapper', 'Load_LUT_file',obj.board_number, obj.lut_path);
                end
            
            else
                fprintf('Blink SDK 4851 was not constructed (found %u SLM controllers; is the SLM connected?)\n', obj.num_boards_found);
                if obj.num_boards_found > 0         % Delete_SDK may hit the same null SDK when nothing was made
                    calllib('Blink_C_wrapper', 'Delete_SDK');
                    disp('Deleted SDK')
                end
                unloadlibrary('Blink_C_wrapper');
            end

        end
        %%
        function write_image(ops, image_pointer)
            % loads image 857 ver
            %ops.val_write = calllib('Blink_C_wrapper', 'Write_image', ops.board_number, image_pointer,...
            %        ops.width*ops.height, ops.wait_For_Trigger, ops.flip_immediate,...
            %        ops.external_Pulse, ops.output_pulse_image_refresh, ops.timeout_ms);
            
            % loads image 851 ver
            ops.val_complete = calllib('Blink_C_wrapper', 'Write_image', ops.board_number, image_pointer,...
                    ops.width*ops.height, ops.wait_For_Trigger, ... % ops.flip_immediate
                    ops.external_Pulse, ops.output_pulse_image_refresh, ops.timeout_ms);    % 
            
        end
        function write_image_OD(ops, image_pointer)
            ops.val_complete = calllib('Blink_C_wrapper', 'Write_overdrive_image', ops.board_number, image_pointer, ...
                    ops.wait_For_Trigger, ops.external_Pulse, ops.timeout_ms);
        end
        function write_complete = image_write_complete(ops, timeout_ms)
            % waits until the last image is shown (trigger on: until the trigger flips it); 0 = done, -1 = timed out
            if nargin < 2
                timeout_ms = ops.timeout_ms;
            end
            write_complete = calllib('Blink_C_wrapper', 'ImageWriteComplete', ops.board_number, timeout_ms);
            ops.val_complete = write_complete;
        end
        function load_lut(ops)
            if ops.SDK_created
                if ~ops.is_OD
                    fprintf('Uploading lut %s\n', ops.lut_path);
                    ops.val_complete = calllib('Blink_C_wrapper', 'Load_LUT_file',ops.board_number, ops.lut_path);
                else
                    % OverDrive Plus: re-load the regional init LUT (manual 7.4.1; the hardware LUT stays linear)
                    fprintf('Uploading overdrive regional lut %s\n', ops.init_lut_fpath);
                    ops.val_complete = calllib('Blink_C_wrapper', 'Load_overdrive_LUT_file', ops.init_lut_fpath);
                    fprintf('Load_overdrive_LUT_file returned %d (not yet rig-tested: if the SLM response did not change, deactivate + activate)\n', ops.val_complete);
                end
            end
        end
        function load_linear_lut(ops)
            ops.val_complete = calllib('Blink_C_wrapper', 'Load_linear_LUT',ops.board_number);
        end
        
        function close(ops)
            % Always call Delete_SDK before exiting
            if ops.SDK_created
                if ops.is_OD        % power off before Delete_SDK (Meadowlark ODP example); after it the SDK is gone
                    calllib('Blink_C_wrapper', 'SLM_power', 0);
                end
                calllib('Blink_C_wrapper', 'Delete_SDK');
                disp('Deleted SDK')
                ops.SDK_created = 0;
            end
            
            %destruct
            if libisloaded('Blink_C_wrapper')
                unloadlibrary('Blink_C_wrapper');
            end
        end
        
        function pointer = add_WFC(ops, pointer)
            % add the WFC phase: in gray levels a + b mod 256 (= mod 2pi); integer, ~1.5 ms (was ~45 ms
            % complex double, D8). New pointer: writing into the caller's would add it again on reuse (B5)
            if ~isempty(ops.WFC_v16)
                pointer = libpointer('uint8Ptr', uint8(bitand(uint16(pointer.Value) + ops.WFC_v16, 255)));
            end
        end
        function set.WFC_im(ops, im)
            % done once when the WFC is set, not on every write
            if isempty(im)
                ops.WFC_im = []; ops.WFC_v16 = [];
                return
            end
            if ~isa(im, 'uint8') || ~ismatrix(im) || (~isempty(ops.height) && ~isequal(size(im), [ops.height, ops.width]))
                error('WFC image must be %dx%d uint8 grayscale (got %s %s)', ops.height, ops.width, class(im), mat2str(size(im)));
            end
            ops.WFC_im = im;
            ops.WFC_v16 = uint16(reshape(im', [], 1));      % row-major, as the image pointer
        end
    end
end


