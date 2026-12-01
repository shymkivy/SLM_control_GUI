function L = f_sg_ops_lists(ops)
% The keyed lists in ops (struct arrays), their key fields and the template a new entry starts from
% (f_sg_default_templates). Used by f_sg_entry_spec (add / set / remove entries) and the rig file log (f_sg_apply_local_ops).
t = f_sg_default_templates();
L.SLM_params = struct('keys', {t.keys.SLM}, 'template', t.SLM);
L.objectives = struct('keys', {t.keys.objective}, 'template', t.objective);
L.region_list = struct('keys', {t.keys.region}, 'template', t.region);
L.region_params = struct('keys', {t.keys.region_params}, 'template', t.region_params);
pat = struct('pat_name', '', 'xyz_pts', [], 'SLM_region', '');      % pattern groups have no template: their fields
if nargin && isfield(ops, 'xyz_patterns') && ~isempty(ops.xyz_patterns)
    for f = fieldnames(ops.xyz_patterns)'
        if ~isfield(pat, f{1}); pat.(f{1}) = []; end
    end
end
L.xyz_patterns = struct('keys', {{'pat_name'}}, 'template', pat);
end
