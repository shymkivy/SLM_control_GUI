function ops = f_imageGen_load(ops)

%% SLM params
if ~exist('ops', 'var')
    ops = struct;
end

% imGen<imageGen_ver>.m (12-31; an unknown version now stops with a message, was: printed, then an undefined igObj)
ops.igObj = f_sg_make_sdk_obj('imGen', ops.imageGen_ver, ops.imageGen_dir);

% %% directories
% % library path
% if ~isfield(ops, 'imageGen_dir') % where is SDK
%     ops.imageGen_dir = 'C:\Program Files\Meadowlark Optics\Blink OverDrive Plus\SDK';
% end
% 
% %%
% % This loads the image generation functions
% if exist([ops.imageGen_dir '\ImageGen.dll'], 'file')
%     if ~libisloaded('ImageGen')
%         loadlibrary([ops.imageGen_dir '\ImageGen.dll'], [ops.imageGen_dir '\ImageGen.h']);
%     end
% else
%     warning('image gen dll does not exist in %s', ops.imageGen_dir)
% end

end