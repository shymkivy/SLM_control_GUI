function list = f_sg_modify_entry(list, type, entry)
% Rig file (f_SLM_local_ops.m): MODIFY some fields of an entry, written like f_SLM_default_ops writes entries:
%   slm = struct();  slm.SLM_name = 'BNS1920';  slm.lut_fname = 'my.lut';
%   ops.SLM_params = f_sg_modify_entry(ops.SLM_params, 'SLM', slm);
% That name there (ignoring case): only the given fields are replaced; its other fields, and later repo changes
% to them, are kept (the name keeps its spelling). Not there: the entry is added (the template fills the rest).
% Never fails because of what the defaults contain. A typo field or a missing key stops with an error.
% For the whole entry use f_sg_add_entry. type: 'SLM', 'objective', 'region', 'region_params', 'pattern'.

spec = f_sg_entry_spec(type, list);
names = f_sg_entry_key(entry, spec);
f_sg_entry_check_fields(entry, spec, list, names);
j = f_sg_entry_find(list, spec, names);
if ~isempty(j)                                         % keep the existing spelling of the name
    for k = 1:numel(spec.keys)
        entry.(spec.keys{k}) = list(j).(spec.keys{k});
    end
end
list = f_sg_merge_entries(list, entry, spec.keys, spec.template);
end
