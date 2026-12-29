function ops = f_sg_apply_local_ops(ops)
% Rig-only settings (C9, 12-01): <GUI_dir>\f_SLM_local_ops.m (git-ignored; template: examples\f_SLM_local_ops_example.m),
% applied at the end of f_SLM_default_ops, so the GUI and the calibration scripts all get it. Order of the config:
% f_SLM_default_ops (repo) -> f_SLM_local_ops.m (this rig) -> saved state (GUI additions only, loaded at start) -> live GUI edits.
% No file = the repo defaults. A new top-level field (a typo) stops with an error. The folders derived from
% calibration_dir / save_dir follow a changed base unless the rig file sets them too. The changes are printed.

p = fullfile(ops.GUI_dir, 'f_SLM_local_ops.m');
if ~exist(p, 'file')
    return
end
if isempty(which('f_SLM_local_ops'))
    addpath(ops.GUI_dir);
end
w = which('f_SLM_local_ops');
if ~strcmpi(w, p)
    error('f_SLM_local_ops: %s is shadowed by %s on the MATLAB path', p, w);
end

before = ops;
ops = f_SLM_local_ops(ops);

bad = setdiff(fieldnames(ops), fieldnames(before));
if ~isempty(bad)
    error('f_SLM_local_ops.m: unknown setting(s) %s (typo? only fields f_SLM_default_ops defines can be set)', ...
        strjoin(bad, ', '));
end
gone = setdiff(fieldnames(before), fieldnames(ops));
if ~isempty(gone)
    error('f_SLM_local_ops.m: removed setting(s) %s (set a value instead)', strjoin(gone, ', '));
end

% folders derived from calibration_dir / save_dir follow a changed base, unless set here too
derived = fieldnames(f_sg_ops_dirs(struct('calibration_dir', '', 'save_dir', '')));
derived = setdiff(derived, {'calibration_dir', 'save_dir'});
set_here = derived(cellfun(@(f) ~isequal(ops.(f), before.(f)), derived));
ops = f_sg_ops_dirs(ops, set_here);
if ~isempty(ops.SLM_params) && ~isfield(ops.SLM_params, 'lut_dir')   % list rebuilt here (ops.SLM_params = [] + add)
    [ops.SLM_params.lut_dir] = deal([]);
end
for k = 1:numel(ops.SLM_params)                   % each SLM's lut_dir: ops.lut_dir (derived), unless set here;
    d = ops.SLM_params(k).lut_dir;                % also for SLM entries added / replaced here (they have none)
    if isempty(d) || (~isequal(ops.lut_dir, before.lut_dir) && isequal(d, before.lut_dir))
        ops.SLM_params(k).lut_dir = ops.lut_dir;
    end
end

L = f_sg_ops_lists(ops);
lines = {};
for f = fieldnames(ops)'
    if isequaln(before.(f{1}), ops.(f{1}))
        continue
    end
    if isfield(L, f{1})
        lines{end+1} = sprintf('   %s: %s', f{1}, f_list_changes(before.(f{1}), ops.(f{1}), L.(f{1}))); %#ok<AGROW>
    else
        lines{end+1} = sprintf('   %s = %s', f{1}, f_show(ops.(f{1}))); %#ok<AGROW>
    end
end
if isempty(lines)
    fprintf('Local ops (%s): no changes\n', p);
else
    fprintf('Local ops (%s):\n%s\n', p, strjoin(lines, newline));
end
end

function s = f_list_changes(old, new, spec)
% "added X; removed Y; changed Z (fields)" for a keyed list
ko = f_keys(old, spec.keys);
kn = f_keys(new, spec.keys);
parts = {};
add = kn(~ismember(lower(kn), lower(ko)));          % keys compare ignoring case, as everywhere in the GUI
rem = ko(~ismember(lower(ko), lower(kn)));
if ~isempty(add); parts{end+1} = ['added ' strjoin(add, ', ')]; end
if ~isempty(rem); parts{end+1} = ['removed ' strjoin(rem, ', ')]; end
for k = kn(ismember(lower(kn), lower(ko)))
    o = old(strcmpi(ko, k{1}));
    n = new(strcmpi(kn, k{1}));
    fl = {};
    for f = fieldnames(n)'
        if isfield(o, f{1})
            same = isequaln(o.(f{1}), n.(f{1}));
        else
            same = ~isfield(spec.template, f{1}) || isequaln(spec.template.(f{1}), n.(f{1}));   % only filled from the template
        end
        if ~same; fl{end+1} = f{1}; end %#ok<AGROW>
    end
    if ~isempty(fl); parts{end+1} = sprintf('changed %s (%s)', k{1}, strjoin(fl, ', ')); end %#ok<AGROW>
end
if isempty(parts); parts = {'replaced'}; end
s = strjoin(parts, '; ');
end

function k = f_keys(list, keys)
k = cell(1, numel(list));
for n = 1:numel(list)
    k{n} = strjoin(cellfun(@(f) char(list(n).(f)), keys, 'UniformOutput', false), ' | ');
end
end

function s = f_show(v)
if ischar(v) || isstring(v)
    s = ['''' char(v) ''''];
elseif (isnumeric(v) || islogical(v)) && numel(v) <= 6
    s = mat2str(v);
else
    s = sprintf('(%s %s)', mat2str(size(v)), class(v));
end
end
