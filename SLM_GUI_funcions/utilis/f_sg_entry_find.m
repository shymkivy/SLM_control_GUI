function j = f_sg_entry_find(list, spec, names)
% Index of the entry named `names` (key values, ignoring case, as everywhere in the GUI); [] if none.
j = [];
if isempty(list)                                   % the first entry: list = [] (no fields yet)
    return
end
hit = true(1, numel(list));
for k = 1:numel(spec.keys)
    hit = hit & strcmpi({list.(spec.keys{k})}, names{k});
end
j = find(hit, 1);
end
