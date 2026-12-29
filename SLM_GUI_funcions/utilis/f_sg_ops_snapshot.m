function f_sg_ops_snapshot(app)
% What the ops files define (f_SLM_default_ops + f_SLM_local_ops, merged into the store at startup), kept as
% app.SLM_ops.ops_keys: the saved state holds only additions to these and never changes them (12-29, master; as the
% Python GUI's SLM_saved_state.yml): region names, region-params keys (SLM|objective|region), pattern group names,
% each SLM's regions_use. Called once, at the end of f_sg_load_default_ops.
ops = app.SLM_ops;
k.region = lower({ops.region_list.reg_name});
k.region_params = lower(arrayfun(@(e) strjoin({e.SLM_name, e.obj_name, e.reg_name}, '|'), app.region_obj_params, ...
    'UniformOutput', false));
k.pattern = lower({app.xyz_patterns.pat_name});              % + the ops groups of regions this SLM doesn't use
if isfield(ops, 'xyz_patterns') && ~isempty(ops.xyz_patterns)
    k.pattern = unique([k.pattern, lower({ops.xyz_patterns.pat_name})]);
end
k.slm = struct('SLM_name', {ops.SLM_params.SLM_name}, 'regions_use', {ops.SLM_params.regions_use});
app.SLM_ops.ops_keys = k;
end
