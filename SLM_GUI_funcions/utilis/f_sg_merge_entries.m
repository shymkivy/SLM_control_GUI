function out = f_sg_merge_entries(base, over, keys, template)
% Keyed merge of two config layers (struct arrays), as MATLAB_CONFIG_LAYERS_PLAN.md:
%   an entry of `over` whose key (the `keys` fields, case-insensitive) is in `base` replaces the fields it
%   has (f_copy_fields: present = wins, even if empty); a new key is appended. Every entry is then completed
%   with the template fields it lacks (a field missing entirely, e.g. an older ops file).
% base / over may be [] or empty. Output: 1 x n struct array, fields in template order, then any others.

items = {};
if ~isempty(base)
    items = num2cell(base(:)');
end
item_keys = cellfun(@(s) f_key(s, keys), items, 'UniformOutput', false);

if ~isempty(over)
    for n = 1:numel(over)
        o = over(n);
        k = f_key(o, keys);
        j = find(strcmpi(k, item_keys), 1);
        if isempty(j)
            items{end+1} = f_copy_fields(template, o); %#ok<AGROW>
            item_keys{end+1} = k; %#ok<AGROW>
        else
            items{j} = f_copy_fields(items{j}, o);
        end
    end
end

% same fields everywhere: template fields first, then any extra field an entry has
names = fieldnames(template)';
for n = 1:numel(items)
    names = [names, setdiff(fieldnames(items{n})', names, 'stable')]; %#ok<AGROW>
end
for n = 1:numel(items)
    s = items{n};
    for f = names
        if ~isfield(s, f{1})
            if isfield(template, f{1}); s.(f{1}) = template.(f{1}); else; s.(f{1}) = []; end
        end
    end
    items{n} = orderfields(s, names);
end
if isempty(items)
    out = repmat(orderfields(template, fieldnames(template)'), 1, 0);
else
    out = [items{:}];
end

end

function k = f_key(s, keys)
% key string of one entry: its key fields joined (missing key field = error, fail loud)
parts = cell(1, numel(keys));
for n = 1:numel(keys)
    if ~isfield(s, keys{n}) || isempty(s.(keys{n}))
        error('config entry without key field ''%s'' (keys: %s)', keys{n}, strjoin(keys, ', '));
    end
    parts{n} = char(s.(keys{n}));
end
k = strjoin(parts, char(30));
end
