function f_sg_load_region_list(app)
ops = app.SLM_ops;

region_list = ops.default_region_list;
if isfield(ops, 'region_list')
    if ~isempty(ops.region_list)
        region_list = ops.region_list;
    end
end

region_list = f_sg_regions_for_slm(app, region_list);

if isempty(region_list)
    region_list = ops.default_region_list;
end

app.region_list = region_list;
app.SelectRegionDropDown.Items = {region_list.reg_name};
app.CurrentregionDropDown.Items = {region_list.reg_name};

app.SelectRegionDropDown.Value = region_list(1).reg_name;
app.CurrentregionDropDown.Value = region_list(1).reg_name;

end