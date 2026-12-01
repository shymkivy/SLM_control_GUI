function spec = f_sg_entry_spec(type, list)
% One config entry type: the ops list it lives in, its key field(s) and the template for missing fields
% (f_sg_default_templates). Shared by f_sg_add_entry / f_sg_modify_entry.
% type: 'SLM' (ops.SLM_params, key SLM_name), 'objective' (objectives, obj_name), 'region' (region_list, reg_name),
%       'region_params' (region_params, SLM_name + obj_name + reg_name), 'pattern' (xyz_patterns, pat_name).
% list (optional): the current list, so a pattern accepts the fields its entries have.
lists = struct('SLM', 'SLM_params', 'objective', 'objectives', 'region', 'region_list', ...
    'region_params', 'region_params', 'pattern', 'xyz_patterns');
if ~ischar(type) || ~isfield(lists, type)
    error('config: unknown entry type ''%s'' (types: %s)', char(string(type)), strjoin(fieldnames(lists), ', '));
end
ops_like = struct();
if nargin > 1 && ~isempty(list)
    ops_like.(lists.(type)) = list;
end
L = f_sg_ops_lists(ops_like);
spec = L.(lists.(type));
spec.list = lists.(type);
spec.type = type;
end
