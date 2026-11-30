function f_sg_load_load_regobj_params(app)
% app.region_obj_params = the store of region params of every SLM (layers 1 + 2: templates under
% f_SLM_default_ops region_params, f_sg_load_default_ops). An SLM / objective / region without params
% has no entry: the region editor shows new defaults (f_sg_new_reg_params), uploads refuse it until
% Save region (f_sg_get_reg_deets). Called once at startup; the SLM switch keeps the store.
app.region_obj_params = app.SLM_ops.region_params;
end
