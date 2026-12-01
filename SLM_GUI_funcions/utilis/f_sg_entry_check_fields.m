function f_sg_entry_check_fields(entry, spec, list, names)
% A field neither the template nor the list's entries have is a typo: stop with an error naming it.
allowed = fieldnames(spec.template);
if ~isempty(list)
    allowed = union(allowed, fieldnames(list));
end
bad = setdiff(fieldnames(entry), allowed);
if ~isempty(bad)
    error('config: %s ''%s'' has unknown field(s) %s (typo?)', spec.type, strjoin(names, ' | '), strjoin(bad, ', '));
end
end
