function report = cleanup_ao_run_files(folders, dry_run, keep_backup, tol)
% Remove the recomputable Zernike mode stacks from saved AO optimization runs (zernike_scan_data_*.mat):
%   ao_data.all_modes_phase                        (saved until 11-05, ~250 MB per run)
%   ao_data.ao_params.region_params.AO_wf.all_modes (the region's AO copy of the same stack)
% Each is replaced by its mode list (zernike_nm_all), from which f_sg_gen_zernike_modes rebuilds it:
%   all_modes = f_sg_gen_zernike_modes(ao_data.ao_params.region_params, ao_data.zernike_nm_all)
%
%   cleanup_ao_run_files(folder)                 % dry run (default): lists, writes nothing
%   cleanup_ao_run_files(folder, false)          % clean; originals moved to <folder>\backup_all_modes\
%   cleanup_ao_run_files(folder, false, false)   % clean; originals deleted after the checks pass
%   cleanup_ao_run_files(folder, false, true, 0) % only if the rebuild is bit-exact (default tol 1e-10)
%
% A file is only replaced when all checks pass, else it is left untouched:
%   1) each stack is rebuilt from the file's own region params + mode list and must match within
%      tol (rounding only: 2023 files rebuild to ~1e-14 in R2025a; a wrong rebuild differs by >= 1e-3).
%      The max difference is stored next to the mode list (all_modes_rebuild_maxdiff)
%   2) the cleaned data is written to a new file, reloaded, and must equal what was meant to be
%      written, field by field (nothing else changed)
% Only v7.3 files with ao_data are looked at. Run with SLM_GUI_funcions on the path.

if nargin < 2; dry_run = true; end
if nargin < 3; keep_backup = true; end
if nargin < 4; tol = 1e-10; end
if ischar(folders) || isstring(folders); folders = cellstr(folders); end

report = struct('file', {}, 'status', {}, 'removed_mb', {}, 'mb_before', {}, 'mb_after', {}, 'note', {});
% find the files that still hold a stack first (HDF5 structure only, no data read), so the
% progress can show k / N and files with nothing to remove are never loaded
cand = {};
cand_mb = [];
mode_str = 'DRY RUN, nothing is written';
if ~dry_run; mode_str = 'CLEANING'; end
fprintf('%s (tol %g)\nLooking for AO run files that still hold a Zernike stack:\n', mode_str, tol);
for n_f = 1:numel(folders)
    fprintf('Listing %s ...\n', folders{n_f}); drawnow;
    files = dir(fullfile(folders{n_f}, '**', '*.mat'));
    sub = unique({files.folder});
    for n_s = 1:numel(sub)
        in = files(strcmp({files.folder}, sub{n_s}));
        if contains(sub{n_s}, 'backup')
            n_orphan = 0;                         % original missing = a run interrupted between its two moves
            for n = 1:numel(in)
                if ~exist(fullfile(fileparts(sub{n_s}), in(n).name), 'file')
                    fprintf(2, '  !! %s: only in %s (run interrupted?). Move it back to %s, then rerun.\n', ...
                        in(n).name, sub{n_s}, fileparts(sub{n_s}));
                    n_orphan = n_orphan + 1;
                end
            end
            fprintf('  %s: %d .mat (backup folder, skipped%s)\n', sub{n_s}, numel(in), ...
                f_if(n_orphan > 0, sprintf(', %d WITHOUT their original', n_orphan), ''));
            continue;
        end
        fprintf('  %s: %d .mat\n', sub{n_s}, numel(in)); drawnow;
        n_hit = 0; mb_hit = 0;
        for n = 1:numel(in)
            p = fullfile(in(n).folder, in(n).name);
            if endsWith(in(n).name, '.cleanup_tmp.mat'); continue; end
            [is_ao, has_phase, has_wf] = f_h5_scan(p);
            if has_phase || has_wf
                what = strjoin([f_if(has_phase, {'all_modes_phase'}, {}), f_if(has_wf, {'AO_wf.all_modes'}, {})], ' + ');
                cand{end+1} = p; %#ok<AGROW>
                cand_mb(end+1) = in(n).bytes/1e6; %#ok<AGROW>
                n_hit = n_hit + 1; mb_hit = mb_hit + in(n).bytes/1e6;
            elseif is_ao
                what = 'AO run, nothing to remove';
            else
                what = '-';
            end
            fprintf('     %-58s %6.0f MB  %s\n', in(n).name, in(n).bytes/1e6, what); drawnow;
        end
        fprintf('  -> %d files with a stack (%.1f GB)\n', n_hit, mb_hit/1e3);
    end
end
fprintf('\n%d files (%.1f GB) to check, one by one:\n', numel(cand), sum(cand_mb)/1e3); drawnow;

t_start = tic;
for n = 1:numel(cand)
    p = cand{n};
    fprintf('[%d/%d] %s (%.0f MB) ... ', n, numel(cand), p, cand_mb(n)); drawnow;
    t_file = tic;
    r = struct('file', p, 'status', '', 'removed_mb', 0, 'mb_before', cand_mb(n), 'mb_after', NaN, 'note', '');
    try
        r = f_clean_one(p, r, dry_run, keep_backup, tol);
    catch err
        r.status = 'error, untouched';
        r.note = err.message;
    end
    fprintf('%s  (%.0f MB of stacks%s; %.0f s)\n', upper(r.status), r.removed_mb, f_after_str(r), toc(t_file));
    if ~isempty(r.note); fprintf('     %s\n', r.note); end
    report(end+1) = r; %#ok<AGROW>
end
fprintf('\nDone in %.1f min\n', toc(t_start)/60);

st = {report.status};
fprintf('\n%d AO run files: %d cleaned, %d would clean, %d nothing to remove, %d untouched (check failed / error)\n', ...
    numel(report), sum(strcmp(st, 'cleaned')), sum(strcmp(st, 'would clean')), sum(strcmp(st, 'nothing to remove')), ...
    sum(startsWith(st, {'skipped', 'error'})));
done = strcmp(st, 'cleaned');
if any(done)
    fprintf('Disk: %.0f MB -> %.0f MB on the cleaned files\n', sum([report(done).mb_before]), sum([report(done).mb_after]));
end
end

function r = f_clean_one(p, r, dry_run, keep_backup, tol)
s = load(p);
ao = s.ao_data;
notes = {};
removed = 0;

% 1) ao_data.all_modes_phase
if isfield(ao, 'all_modes_phase') && ~isempty(ao.all_modes_phase)
    [ok, nm, msg, md] = f_rebuild_matches(ao.all_modes_phase, f_get(ao, {'ao_params', 'region_params'}), tol);
    if ok
        removed = removed + f_mb(ao.all_modes_phase);
        ao.all_modes_phase = [];
        if ~isfield(ao, 'zernike_nm_all'); ao.zernike_nm_all = nm; end
        ao.all_modes_rebuild_maxdiff = md;
        notes{end+1} = sprintf('all_modes_phase rebuild max |diff| %g', md);
    else
        notes{end+1} = ['all_modes_phase kept: ' msg];
    end
end
% 2) the region's AO copy: ao_data.ao_params.region_params.AO_wf.all_modes
wf = f_get(ao, {'ao_params', 'region_params', 'AO_wf'});
if isstruct(wf) && isscalar(wf) && isfield(wf, 'all_modes') && ~isempty(wf.all_modes)
    [ok, nm, msg, md] = f_rebuild_matches(wf.all_modes, ao.ao_params.region_params, tol);
    if ok
        removed = removed + f_mb(wf.all_modes);
        wf.all_modes = [];
        wf.zernike_nm_all = nm;
        wf.all_modes_rebuild_maxdiff = md;
        notes{end+1} = sprintf('region AO_wf.all_modes rebuild max |diff| %g', md);
        ao.ao_params.region_params.AO_wf = wf;
    else
        notes{end+1} = ['region AO_wf.all_modes kept: ' msg];
    end
end
r.removed_mb = removed;
r.note = strjoin(notes, '; ');
if removed == 0
    if isempty(notes); r.status = 'nothing to remove'; else; r.status = 'skipped (rebuild differs)'; end
    return;
end
if dry_run
    r.status = 'would clean';
    return;
end

% 3) write a new file, reload, compare field by field with what was meant to be written
s2 = s;
s2.ao_data = ao;
tmp = [p(1:end-4) '.cleanup_tmp.mat'];
if exist(tmp, 'file'); delete(tmp); end
save(tmp, '-struct', 's2', '-v7.3');
t = load(tmp);
[same, where] = f_equal(t, s2, 's');
if ~same
    delete(tmp);
    r.status = 'skipped (write check)';
    r.note = ['the written file differs at ' where '; original untouched'];
    return;
end

% 4) all checks passed: keep or drop the original, put the cleaned file in its place
if keep_backup
    bdir = fullfile(fileparts(p), 'backup_all_modes');
    if ~exist(bdir, 'dir'); mkdir(bdir); end
    [~, nme, ext] = fileparts(p);
    bfile = fullfile(bdir, [nme ext]);
    if exist(bfile, 'file')
        delete(tmp);
        r.status = 'skipped (backup exists)';
        r.note = ['a backup already exists: ' bfile '; original untouched'];
        return;
    end
    movefile(p, bfile);
else
    delete(p);
end
movefile(tmp, p);
d = dir(p);
r.mb_after = d.bytes/1e6;
r.status = 'cleaned';
end

function [ok, nm, msg, md] = f_rebuild_matches(modes, reg, tol)
% rebuild the stack from the file's region params; it must match within tol
ok = false; nm = []; msg = ''; md = NaN;
need = {'SLMm', 'SLMn', 'phase_diameter', 'zero_outside_phase_diameter'};
if ~isstruct(reg) || ~all(isfield(reg, need))
    msg = 'region params lack SLMm/SLMn/phase_diameter/zero_outside_phase_diameter';
    return;
end
n_modes = size(modes, 3);
Zmax = round((-3 + sqrt(1 + 8*n_modes))/2);         % n_modes = (Zmax+1)(Zmax+2)/2
if (Zmax+1)*(Zmax+2)/2 ~= n_modes
    msg = sprintf('%d modes is not a full set of orders 0..Zmax', n_modes);
    return;
end
nm = f_sg_get_zernike_mode_nm(0:Zmax);
rebuilt = f_sg_gen_zernike_modes(reg, nm);
if ~isequal(size(rebuilt), size(modes))
    msg = sprintf('rebuilt size %s ~= saved %s', mat2str(size(rebuilt)), mat2str(size(modes)));
else
    md = max(abs(rebuilt(:) - double(modes(:))));
    if md > tol
        msg = sprintf('rebuilt stack differs from the saved one (max |diff| %g > tol %g)', md, tol);
    else
        ok = true;
    end
end
end

function [same, where] = f_equal(a, b, path)
% deep comparison; any doubt counts as different
same = true; where = '';
if ~strcmp(class(a), class(b)) || ~isequal(size(a), size(b))
    same = false; where = path; return;
end
if isstruct(a)
    fa = sort(fieldnames(a)); fb = sort(fieldnames(b));
    if ~isequal(fa, fb); same = false; where = [path ' (fields)']; return; end
    for k = 1:numel(a)
        for n = 1:numel(fa)
            [same, where] = f_equal(a(k).(fa{n}), b(k).(fa{n}), sprintf('%s(%d).%s', path, k, fa{n}));
            if ~same; return; end
        end
    end
elseif iscell(a)
    for k = 1:numel(a)
        [same, where] = f_equal(a{k}, b{k}, sprintf('%s{%d}', path, k));
        if ~same; return; end
    end
elseif isa(a, 'function_handle')
    same = strcmp(func2str(a), func2str(b));
else
    try
        same = isequaln(a, b);
    catch
        same = false;
    end
end
if ~same && isempty(where); where = path; end
end

function v = f_get(s, path)
v = s;
for k = 1:numel(path)
    if isstruct(v) && isscalar(v) && isfield(v, path{k}); v = v.(path{k}); else; v = []; return; end
end
end

function mb = f_mb(x) %#ok<INUSD> used by name in whos
w = whos('x');
mb = w.bytes/1e6;
end

function [is_ao, has_phase, has_wf] = f_h5_scan(p)
% v7.3 files are HDF5: look for the stacks by path, without reading data (fast over the network)
is_ao = false; has_phase = false; has_wf = false;
if ~is_v73(p); return; end
fid = H5F.open(p, 'H5F_ACC_RDONLY', 'H5P_DEFAULT');
c = onCleanup(@() H5F.close(fid));
is_ao = f_h5_link(fid, '/ao_data');
if is_ao
    has_phase = f_h5_nonempty(fid, '/ao_data/all_modes_phase');
    has_wf = f_h5_nonempty(fid, '/ao_data/ao_params/region_params/AO_wf/all_modes');
end
end

function tf = f_h5_link(fid, path)
parts = strsplit(path(2:end), '/');
cur = '';
tf = false;
for k = 1:numel(parts)
    cur = [cur '/' parts{k}]; %#ok<AGROW>
    try
        if ~H5L.exists(fid, cur, 'H5P_DEFAULT'); return; end
    catch
        return;                                 % the parent is an array (e.g. AO_wf = []), not a struct
    end
end
tf = true;
end

function tf = f_h5_nonempty(fid, path)
% a dataset that is not MATLAB's [] placeholder (attribute MATLAB_empty)
tf = false;
if ~f_h5_link(fid, path); return; end
try
    did = H5D.open(fid, path);
catch
    return;                                     % a group (struct), not an array
end
try
    aid = H5A.open(did, 'MATLAB_empty');        % present = MATLAB saved [] here
    H5A.close(aid);
    tf = false;
catch
    tf = true;
end
H5D.close(did);
end

function v = f_if(c, a, b)
if c; v = a; else; v = b; end
end

function s = f_after_str(r)
if isnan(r.mb_after); s = ''; else; s = sprintf('; file %.0f -> %.0f MB', r.mb_before, r.mb_after); end
end

function tf = is_v73(p)
fid = fopen(p, 'r');
hdr = fread(fid, 128, '*char')';
fclose(fid);
tf = contains(hdr, 'MATLAB 7.3');
end
