function names = f_sg_entry_key(entry, spec)
% The name of a config entry (its key field values, as text); a missing key stops with an error.
names = cell(1, numel(spec.keys));
for k = 1:numel(spec.keys)
    f = spec.keys{k};
    if ~isfield(entry, f) || isempty(entry.(f))
        error('config: a %s entry has no %s', spec.type, f);
    end
    names{k} = char(entry.(f));
end
end
