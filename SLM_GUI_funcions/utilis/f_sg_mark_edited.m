function f_sg_mark_edited(app, typ, key)
% Record that a config entry was changed in the GUI (layer 4; 12-29: the saved state no longer uses it, it holds additions only, f_sg_state_save)
% (layer 3, MATLAB_CONFIG_LAYERS_PLAN.md). typ: 'SLM' | 'region' | 'region_params';
% key: SLM_name | reg_name | {SLM_name, obj_name, reg_name}.
if iscell(key); key = strjoin(key, '|'); end
ops = app.SLM_ops;
if ~isfield(ops, 'gui_edited') || ~isfield(ops.gui_edited, typ)
    ops.gui_edited.(typ) = {};
end
if ~any(strcmpi(ops.gui_edited.(typ), key))
    ops.gui_edited.(typ){end+1} = key;
end
app.SLM_ops = ops;
end
