function f_sg_load_region_list(app)
% app.region_list = the view of the SLM in use: the region geometries of the store (SLM_ops.region_list,
% every region) that this SLM uses (regions_use). Never edited directly (MATLAB_CONFIG_LAYERS_PLAN.md).
ops = app.SLM_ops;

region_list = f_sg_regions_for_slm(app, ops.region_list);
if isempty(region_list)
    error('SLM ''%s'': none of its regions_use (%s) is in region_list (%s)', ops.SLM_type, ...
        strjoin(ops.SLM_params_use.regions_use, ', '), strjoin({ops.region_list.reg_name}, ', '));
end

app.region_list = region_list;
app.SelectRegionDropDown.Items = {region_list.reg_name};
app.CurrentregionDropDown.Items = {region_list.reg_name};

app.SelectRegionDropDown.Value = region_list(1).reg_name;
app.CurrentregionDropDown.Value = region_list(1).reg_name;

end
