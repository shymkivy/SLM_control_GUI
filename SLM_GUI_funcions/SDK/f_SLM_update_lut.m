function f_SLM_update_lut(ops)

%% global LUT (Load_LUT_file), or for an OverDrive SLM its regional init LUT (Load_overdrive_LUT_file)
if ops.sdkObj.is_OD
    ops.sdkObj.init_lut_fpath = [ops.lut_dir '\' ops.SLM_params_use.init_lut_fname];
else
    ops.sdkObj.lut_path = [ops.lut_dir '\' ops.lut_fname];
end
ops.sdkObj.load_lut()

end
