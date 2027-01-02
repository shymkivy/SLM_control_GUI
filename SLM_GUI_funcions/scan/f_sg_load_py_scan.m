function [scan, scan_data] = f_sg_load_py_scan(fpath)
% Load a Python SLM GUI scan file (scan_*.h5, SLM_GUI_python core/scan/persistence.py): format v2 (12-09, one mode
% at a time) and v3 (12-10/11, a scan of N regions; the only one Python writes now).
%   scan      : the file as is: attrs, events (one row per loop event), stim, patterns (v2), meta, error, extra
%               events.kind: 0 initial upload, 1 frame (EOF), 2 stim change, 3 frame + stim (one upload), 4 missed
%               frame; times in s from t0 (t0 = after the DAQ settle, as tic here); wall clock = attrs.t0_unix + t
%               scan.frame(k): the SLM frame of pattern k (uint8 H x W), rebuilt exactly, if the frames were saved;
%               v2: scan.patterns.<role>.phase: each pattern's phase (rad, before the LUT correction)
%               v3: scan.slots(j): region j (name, role, engine, region, source, params, group_ids, m_idx, n_idx,
%               images h x w x K, phases, order); scan.frames.states (uploads x regions, 0-based image index; row
%               events.pattern + 1), scan.frames.base; events.state / changed (events x regions);
%               scan.stim.changes_slot (0-based region), scan.stim.custom.slot<k> (custom stim of region k)
%   scan_data : MATLAB's own layout (f_sg_EOF_Zscan*.m), for analysis code written for MATLAB scans:
%               frame_start_times(1) = initial upload, (f+1) = frame f of the leader (after its upload; NaN missed),
%               stim_times_types = [t, stim type 1-based (1 = blank)], custom_stim_data (custom stim modes);
%               v3: stim_times_slot = the region (1-based, scan.slots) of each stim_times_types row
% Python indices (pattern, plane, stim, region) are 0-based in scan; scan_data uses MATLAB's 1-based ones.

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
% format v3 (Python since 12-10/11: a scan of N regions): /slots/<k>, /frames, a state column per region in /events
v3 = double(scan.attrs.format_version) >= 3;
if v3
    [scan.slots, scan.frames] = local_v3(fpath, info, groups);
    for nm = {'state', 'changed'}                                       % h5read: regions x events -> events x regions
        if isfield(scan.events, nm{1})
            v = scan.events.(nm{1});
            if iscell(v); v = strcmp(v, 'TRUE'); end                    % h5py bool = HDF5 enum
            scan.events.(nm{1}) = v';
        end
    end
    if isfield(scan.stim, 'custom')
        scan.stim = rmfield(scan.stim, 'custom');
    end
    if any(strcmp(groups, '/stim'))
        sub = info.Groups(strcmp(groups, '/stim')).Groups;
        if ~isempty(sub) && any(strcmp({sub.Name}, '/stim/custom'))
            cg = sub(strcmp({sub.Name}, '/stim/custom')).Groups;        % /stim/custom/<k>: region k's custom stim
            for c = 1:numel(cg)
                k = str2double(cg(c).Name(numel('/stim/custom/') + 1:end));
                scan.stim.custom.(sprintf('slot%d', k)) = local_group(fpath, cg(c).Name, {cg(c).Name});
            end
        end
    end
    scan.frame = @(k) local_frame_v3(scan.slots, scan.frames, k);
else
    scan.frame = @(k) local_frame(scan.patterns, k);
end
scan.extra = local_group(fpath, '/extra', groups);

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
    flips = local_flips(scan);                   % 01-01: SLM trigger: a frame row's t_upload_end is its arming; shown at the flip
    fst(ev.frame(flips) + 1) = ev.t_seen(flips);
    scan_data.frame_start_times = fst;
    scan_data.stim_times_types = [scan.stim.changes_t(:), double(scan.stim.changes_stim(:)) + 1];
    if v3 && isfield(scan.stim, 'changes_slot')
        scan_data.stim_times_slot = double(scan.stim.changes_slot(:)) + 1;   % which region (scan.slots index)
    end
    if v3 && isfield(ev, 'counter') && ~isempty(scan.slots)
        scan_data.scope_frames = local_scope_frames(scan);
    end
end
if isfield(scan.stim, 'custom')
    cs = scan.stim.custom;
    fn = fieldnames(cs);
    if v3 && numel(fn) == 1
        cs = cs.(fn{1});                                                % one scripted region: MATLAB's layout
    end
    scan_data.custom_stim_data = cs;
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
if isempty(gi.Datasets); return; end                                    % only sub-groups (v3 /stim/custom)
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

function [slots, frames] = local_v3(fpath, info, groups)
% /slots/<k> (region k: settings, box, images + phases if saved) and /frames (states written, base)
slots = struct([]);
if any(strcmp(groups, '/slots'))
    sg = info.Groups(strcmp(groups, '/slots')).Groups;
    ks = cellfun(@(n) str2double(n(numel('/slots/') + 1:end)), {sg.Name});
    [~, order] = sort(ks);
    for j = order
        g = sg(j).Name;
        s = struct();
        for a = {'name', 'role', 'engine', 'region'}
            s.(a{1}) = local_str(h5readatt(fpath, g, a{1}));
        end
        for a = {'source', 'params', 'group_ids', 'describe'}
            s.(a{1}) = jsondecode(local_str(h5readatt(fpath, g, a{1})));
        end
        s.n_images = double(h5readatt(fpath, g, 'n_images'));
        s.m_idx = (double(h5readatt(fpath, g, 'm_start')) + 1):double(h5readatt(fpath, g, 'm_stop'));
        s.n_idx = (double(h5readatt(fpath, g, 'n_start')) + 1):double(h5readatt(fpath, g, 'n_stop'));
        names = {};
        if ~isempty(sg(j).Datasets); names = {sg(j).Datasets.Name}; end
        s.images = []; s.phases = []; s.order = [];
        if any(strcmp(names, 'images')); s.images = permute(h5read(fpath, [g '/images']), [2 1 3]); end   % h x w x K
        if any(strcmp(names, 'phases')); s.phases = permute(h5read(fpath, [g '/phases']), [2 1 3]); end
        if any(strcmp(names, 'order')); s.order = double(h5read(fpath, [g '/order'])); end
        slots = [slots, s]; %#ok<AGROW>
    end
end
frames = struct('states', [], 'base', [], 'clocks', {{}});
if any(strcmp(groups, '/frames'))
    fi = info.Groups(strcmp(groups, '/frames'));
    if ~isempty(fi.Attributes) && any(strcmp({fi.Attributes.Name}, 'clocks'))
        c = jsondecode(local_str(h5readatt(fpath, '/frames', 'clocks')));   % events.clock: 0-based index into it
        if ~isempty(c); frames.clocks = cellstr(c); end
    end
    names = {fi.Datasets.Name};
    frames.states = double(h5read(fpath, '/frames/states'))';           % uploads x regions, 0-based image index
    if any(strcmp(names, 'base')); frames.base = h5read(fpath, '/frames/base')'; end
end
end

function sf = local_scope_frames(scan)
% one row per scope frame 1..F (F = the leader's frames x scans per frame): state = the image each region showed at
% the frame's start (0-based as events.state; stim 0 = blank). An upload on an EOF (row counter c) shows from frame
% c + 1; a change between EOFs (DAQ AI, UDP, a timeline in seconds) lands inside the frame after the last EOF seen:
% changed_during = true there, and the next frame starts with it. missed = the EOF before the frame was not seen.
% Python: ScanFile.scope_frames (also since_switch / planned / late). SLM trigger (01-01): armed rows skipped, a flip
% placed at its frame (its counter may be -1)
ev = scan.events;
rows = find(ev.kind ~= 4 & ev.kind ~= 5);     % 01-01: armed rows (kind 5, SLM trigger) are not shown
is_flip = false(numel(ev.kind), 1); is_flip(local_flips(scan)) = true;
pos = zeros(numel(rows), 1); run = 0;
for i = 1:numel(rows)
    r = rows(i);
    if ev.kind(r) == 0; run = 0; pos(i) = 0;
    elseif is_flip(r); run = double(ev.frame(r)); pos(i) = run;   % a flip on EOF c shows from frame c + 1 (as Python)
    elseif ev.counter(r) >= 0; run = double(ev.counter(r)); pos(i) = run;
    else; pos(i) = run + 0.5;
    end
end
st = double(ev.state(rows, :));
lead = scan.slots(double(scan.attrs.leader) + 1);
spf = 1;
if strcmp(lead.role, 'imaging') && isfield(lead.params, 'scans_per_frame'); spf = double(lead.params.scans_per_frame); end
F = double(scan.attrs.completed_frames) * spf;
cnt = (0:F - 1)';
idx = arrayfun(@(c) find(pos <= c, 1, 'last'), cnt);
sf = struct('frame', (1:F)', 'state', st(idx, :), 'changed_during', ismember(cnt + 0.5, pos), ...
    'missed', ismember(cnt, double(ev.frame(ev.kind == 4)) * spf));
end

function f = local_flips(scan)
% SLM-trigger scans: the frame rows (kinds 1, 3) on the trigger clock: the frame armed earlier, shown at the flip
% (Python ScanFile._flips)
f = [];
ev = scan.events;
if ~isfield(scan, 'frames') || ~isfield(scan.frames, 'clocks') || ~isfield(ev, 'clock'); return; end
trig = find(strcmp(scan.frames.clocks, 'slm_trigger')) - 1;
if isempty(trig); return; end
f = find(ismember(double(ev.clock(:)), trig) & ismember(double(ev.kind(:)), [1 3]));
end

function im = local_frame_v3(slots, frames, k)
% SLM frame of pattern k (0-based, as scan.events.pattern): base + each region's image, regions in order
if isempty(frames.base) || any(arrayfun(@(s) isempty(s.images), slots))
    error('f_sg_load_py_scan: the SLM frames were not saved in this scan (Scan tab ''Save SLM patterns'' off)');
end
im = frames.base;
for j = 1:numel(slots)
    im(slots(j).m_idx, slots(j).n_idx) = slots(j).images(:, :, frames.states(k + 1, j) + 1);
end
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
