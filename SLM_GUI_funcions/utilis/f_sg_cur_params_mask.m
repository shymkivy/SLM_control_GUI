function mask = f_sg_cur_params_mask(app)
% Region-params entries of the SLM in use. app.region_obj_params is the store of every SLM
% (MATLAB_CONFIG_LAYERS_PLAN.md): code that loads or checks calibrations loops over these only, so
% other SLMs' settings are never loaded with this SLM's LUT folder, or cleared by it.
if isempty(app.region_obj_params)
    mask = false(1, 0);
else
    mask = strcmpi({app.region_obj_params.SLM_name}, app.SLM_ops.SLM_type);
end
end
