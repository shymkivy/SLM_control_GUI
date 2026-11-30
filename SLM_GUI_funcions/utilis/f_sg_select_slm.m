function f_sg_select_slm(app, SLM_name)
% Make SLM_name the SLM in use, at startup and on SLM switch alike: SLM_type, SLM_params_use (its entry of
% the store SLM_ops.SLM_params; regions_use, SDK, LUT, WFC are read from it), dropdown, region list view.
ops = app.SLM_ops;
idx = strcmpi({ops.SLM_params.SLM_name}, SLM_name);
if ~any(idx)
    error('SLM ''%s'' is not in SLM_params (%s)', SLM_name, strjoin({ops.SLM_params.SLM_name}, ', '));
end
ops.SLM_type = ops.SLM_params(find(idx, 1)).SLM_name;
% the store entry, unless this SLM is already in use (keep what LUT/WFC setup changed, e.g. f_sg_set_lut)
if ~isfield(ops, 'SLM_params_use') || isempty(ops.SLM_params_use) || ~strcmpi(ops.SLM_params_use.SLM_name, ops.SLM_type)
    ops.SLM_params_use = ops.SLM_params(find(idx, 1));
end
app.SLM_ops = ops;
app.SLMtypeDropDown.Items = {ops.SLM_params.SLM_name};
app.SLMtypeDropDown.Value = ops.SLM_type;
f_sg_load_region_list(app);
end
