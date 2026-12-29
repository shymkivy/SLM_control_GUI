function f_sg_set_slm_field(app, field, value)
% Change a setting of the SLM in use in both its store entry (SLM_ops.SLM_params) and SLM_params_use,
% and mark it GUI-edited, so it survives an SLM switch (LUT, WFC, regions_use; not saved, the ops files win, except regions added).
ops = app.SLM_ops;
idx = strcmpi({ops.SLM_params.SLM_name}, ops.SLM_type);
ops.SLM_params(idx).(field) = value;
ops.SLM_params_use.(field) = value;
app.SLM_ops = ops;
f_sg_mark_edited(app, 'SLM', ops.SLM_type);
end
