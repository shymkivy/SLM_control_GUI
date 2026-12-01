function list = f_sg_add_entry(list, type, entry)
% ADD a whole config entry (a plain struct), in f_SLM_default_ops and in the rig file (f_SLM_local_ops.m):
%   slm = struct();  slm.SLM_name = 'BNS1920';  slm.height = 1152;  ...
%   SLM_params = f_sg_add_entry(SLM_params, 'SLM', slm);                % f_SLM_default_ops
%   ops.SLM_params = f_sg_add_entry(ops.SLM_params, 'SLM', slm);        % rig file
% A new name is appended. A name already there (ignoring case) is replaced completely, in its place in the list
% (the name keeps its spelling). Fields not given come from the template defaults (f_sg_default_templates), not
% from an entry it replaces. To change only some fields of an entry use f_sg_modify_entry.
% A field the type doesn't have (a typo) or a missing key stops with an error.
% type: 'SLM', 'objective', 'region', 'region_params', 'pattern' (f_sg_entry_spec).

spec = f_sg_entry_spec(type, list);
names = f_sg_entry_key(entry, spec);
f_sg_entry_check_fields(entry, spec, list, names);
j = f_sg_entry_find(list, spec, names);
if isempty(j)
    list = f_sg_merge_entries(list, entry, spec.keys, spec.template);
    return
end
for k = 1:numel(spec.keys)                          % keep the existing spelling of the name
    entry.(spec.keys{k}) = list(j).(spec.keys{k});
end
rest = list;
rest(j) = [];
merged = f_sg_merge_entries(rest, entry, spec.keys, spec.template);   % the new entry last, same fields as the rest
list = merged([1:j-1, numel(merged), j:numel(merged)-1]);             % back into its place
end
