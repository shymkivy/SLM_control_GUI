function f_sg_initialize_default_regobj_params(app)
% Fallbacks when f_SLM_default_ops has no objective list / region list, and the region-params defaults
% (from the layer-1 templates, f_sg_default_templates: one place for defaults)

idx = 1;

default_objectives(idx).obj_name = '25X_default';
default_objectives(idx).FOV_size = 500;
default_objectives(idx).magnification = 25;

default_region_list(idx).reg_name = 'Full SLM';
default_region_list(idx).height_range = [0, 1];
default_region_list(idx).width_range = [0, 1];

t = f_sg_default_templates();
default_region_params = rmfield(t.region_params, t.keys.region_params);   % values only (no key fields)

app.SLM_ops.default_objectives = default_objectives;
app.SLM_ops.default_region_list = default_region_list;
app.SLM_ops.default_region_params = default_region_params;

end
