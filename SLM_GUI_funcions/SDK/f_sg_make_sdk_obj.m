function obj = f_sg_make_sdk_obj(prefix, ver, arg)
% The SDK / ImageGen object of a version, by class name: prefix 'sdk' -> sdk<ver>.m, 'imGen' -> imGen<ver>.m, in
% this folder (12-31; was an if/elseif per version in f_SLM_initialize, f_sg_params_SLM_type, f_imageGen_load).
% A new SDK version = one class file here (template_sdk.m) + its SDK_ver in the SLM's SLM_params.
% arg: what the class constructor takes (the SLM_params entry; the ImageGen dir). Errors if there is no such class.
ver = char(string(ver));
cls = [prefix ver];
if isempty(ver) || ~isvarname(cls) || exist(cls, 'class') ~= 8
    have = dir(fullfile(fileparts(mfilename('fullpath')), [prefix '*.m']));
    have = erase({have.name}, '.m');
    error('no %s class %s.m for version ''%s'' (have: %s); add one (template: SDK\\template_sdk.m)', ...
          prefix, cls, ver, strjoin(have, ', '));
end
obj = feval(cls, arg);
end
