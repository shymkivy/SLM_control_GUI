function [scan, scan_data] = f_sg_load_py_scan(fpath)
% Load a Python SLM GUI scan file (scan_*.h5, format v2: SLM_GUI_python core/scan/persistence.py, 12-09).
%   scan      : the file as is: attrs, events (one row per loop event), stim, patterns, meta, error
%               events.kind: 0 initial upload, 1 frame (EOF), 2 stim change, 3 frame + stim (one upload), 4 missed
%               frame; times in s from t0 (t0 = after the DAQ settle, as tic here); wall clock = attrs.t0_unix + t
%               scan.frame(k): the SLM frame of pattern k (uint8 H x W), rebuilt exactly, if the frames were saved;
%               scan.patterns.<role>.phase: each pattern's phase (rad, before the LUT correction)
%   scan_data : MATLAB's own layout (f_sg_EOF_Zscan*.m), for analysis code written for MATLAB scans:
%               frame_start_times(1) = initial upload, (f+1) = frame f (after its upload; NaN missed),
%               stim_times_types = [t, stim type 1-based (1 = blank)], custom_stim_data (custom stim modes)
% Python indices (pattern, plane, stim) are 0-based in scan; scan_data uses MATLAB's 1-based stim types.

if ~exist(fpath, 'file')
    error('f_sg_load_py_scan: no file %s', fpath);
end
info = h5info(fpath);
scan = struct();
scan.attrs = local_attrs(info.Attributes);
if ~isfield(scan.attrs, 'format_version') || scan.attrs.format_version < 2
    error('f_sg_load_py_scan: %s is not format v2 (Python scans before 12-09); load it in Python (utils.load_scan)', fpath);
end
groups = {info.Groups.Name};

scan.events = local_group(fpath, '/events', groups);
scan.stim = local_group(fpath, '/stim', groups);
if any(strcmp(groups, '/stim'))
    sub = info.Groups(strcmp(groups, '/stim')).Groups;      % [] when /stim has no sub-group (no custom stim)
    if ~isempty(sub) && any(strcmp({sub.Name}, '/stim/custom'))
        scan.stim.custom = local_group(fpath, '/stim/custom', {'/stim/custom'});
    end
end

% patterns: h5read gives C-order arrays transposed -> back to MATLAB rows x cols
scan.patterns = struct();
if any(strcmp(groups, '/patterns'))
    pg = info.Groups(strcmp(groups, '/patterns'));
    pa = local_attrs(pg.Attributes);
    names = {pg.Datasets.Name};
    if any(strcmp(names, 'index'))
        scan.patterns.index = h5read(fpath, '/patterns/index')';        % N x roles, 0-based
        scan.patterns.roles = jsondecode(pa.roles);
    end
    if any(strcmp(names, 'base'))
        scan.patterns.base = h5read(fpath, '/patterns/base')';
        for r = 1:numel(scan.patterns.roles)
            role = scan.patterns.roles{r};
            st.holo = permute(h5read(fpath, ['/patterns/' role]), [2 1 3]);   % h x w x K, uint8 uploaded
            st.phase = [];                                                  % h x w x K, rad before the LUT
            if any(strcmp(names, [role '_phase']))
                st.phase = permute(h5read(fpath, ['/patterns/' role '_phase']), [2 1 3]);
            end
            st.m_idx = (double(h5readatt(fpath, ['/patterns/' role], 'm_start')) + 1):double(h5readatt(fpath, ['/patterns/' role], 'm_stop'));
            st.n_idx = (double(h5readatt(fpath, ['/patterns/' role], 'n_start')) + 1):double(h5readatt(fpath, ['/patterns/' role], 'n_stop'));
            st.reg_name = h5readatt(fpath, ['/patterns/' role], 'reg_name');
            scan.patterns.(role) = st;
        end
    end
    if any(strcmp(names, 'full'))
        scan.patterns.full = permute(h5read(fpath, '/patterns/full'), [2 1 3]);   % H x W x N
    end
end
scan.frame = @(k) local_frame(scan.patterns, k);

scan.meta = struct();
if any(strcmp(groups, '/meta'))
    mg = info.Groups(strcmp(groups, '/meta'));
    for d = {mg.Datasets.Name}
        scan.meta.(d{1}) = jsondecode(local_str(h5read(fpath, ['/meta/' d{1}])));
    end
end
if any(strcmp(groups, '/error'))
    scan.error.message = local_str(h5read(fpath, '/error/message'));
    scan.error.traceback = local_str(h5read(fpath, '/error/traceback'));
end

% MATLAB layout
scan_data = struct('mode', scan.attrs.mode, 'outcome', scan.attrs.outcome);
if isfield(scan.events, 'kind')
    ev = scan.events;
    is_frame = ismember(ev.kind, [1 3 4]);
    n_frames = max([0; ev.frame(is_frame)]);
    fst = nan(n_frames + 1, 1);
    i0 = find(ev.kind == 0, 1);
    if ~isempty(i0)
        fst(1) = ev.t_upload_end(i0);
    end
    fr = find(is_frame);
    fst(ev.frame(fr) + 1) = ev.t_upload_end(fr);
    scan_data.frame_start_times = fst;
    scan_data.stim_times_types = [scan.stim.changes_t(:), double(scan.stim.changes_stim(:)) + 1];
end
if isfield(scan.stim, 'custom')
    scan_data.custom_stim_data = scan.stim.custom;
end

end

function s = local_attrs(attrs)
s = struct();
for a = 1:numel(attrs)
    v = attrs(a).Value;
    if iscell(v) && isscalar(v); v = v{1}; end
    if isstring(v); v = char(v); end
    s.(matlab.lang.makeValidName(attrs(a).Name)) = v;
end
end

function g = local_group(fpath, name, groups)
g = struct();
if ~any(strcmp(groups, name)); return; end
gi = h5info(fpath, name);
for d = {gi.Datasets.Name}
    v = h5read(fpath, [name '/' d{1}]);
    if isnumeric(v) && isvector(v); v = v(:); end
    g.(d{1}) = v;
end
end

function s = local_str(v)
if iscell(v); v = v{1}; end
s = char(v);
end

function im = local_frame(p, k)
% SLM frame of pattern k (0-based, as scan.events.pattern)
if isfield(p, 'base')
    im = p.base;
    for r = 1:numel(p.roles)
        st = p.(p.roles{r});
        im(st.m_idx, st.n_idx) = st.holo(:, :, p.index(k + 1, r) + 1);
    end
elseif isfield(p, 'full')
    im = p.full(:, :, k + 1);
else
    error('f_sg_load_py_scan: the SLM frames were not saved in this scan');
end
end
