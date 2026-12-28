function m = f_sg_pwo_model(reg1, xyzp, source, point_size, zero_outside, measure)
% Spot model of the Phases + weights point-weight optimizer (port of Python pw_optimizer/model.py SpotModel).
% Spot coefficients c = w.*exp(1i*theta) -> the SLM phase the Superposition upload makes (f_sg_xyz_gen_SLM_phase:
% per-target tilt + defocus, targets with depth 0 outside the pupil) -> spot energies, measure 'disk': the light within
% point_size of each target on the per-depth |FFT|^2, the same numbers as f_sg_simulate_intensity (Estimate intensity);
% measure 'field': the field at each target's exact centre (Di Leonardo 2007) with its true wave, pupil and surround
% parts adding their light (|V|^2 x that part's spot shape; a lone perfect z = 0 spot = all the light); a spot with
% depth or zero-outside is formed by the pupil only (its flat surround goes to the blocked zero order). No point size,
% no pixel grid, no FFT.
% Built once per pattern (masks, planes, defocus factors); f_sg_pwo_evaluate / f_sg_pwo_gradient use it.
%   reg1: SLMm, SLMn, phase_diameter, effective_NA, objective_RI, wavelength, pupil_mask (f_sg_get_reg_deets)
%   xyzp: (N x 3) targets in SLM units (after the XYZ calibration), z in um; source: beam amplitude (f_sg_get_beam_amp)
%   point_size: the spot radius in SLM units (f_sg_um_to_slm_units; 'disk' only); zero_outside: the region's box
if nargin < 6
    measure = 'disk';
end
if ~any(strcmp(measure, {'disk', 'field'}))
    error('f_sg_pwo_model: spot measure ''%s'': disk or field', measure);
end
M = reg1.SLMm;
N = reg1.SLMn;
pd = reg1.phase_diameter;
m.measure = measure;
m.xyz = xyzp;
m.n = size(xyzp, 1);
m.source = source;
m.point_size = point_size;
m.zero_outside = logical(zero_outside);
m.outside = ~reg1.pupil_mask;
m.D = f_sg_DefocusPhase2(reg1);
m.radial = abs(xyzp(:, 3)) > 1e-9;                           % targets with depth: 0 outside the pupil
m.pupil_aperture = m.radial | m.zero_outside;               % formed by the pupil only: no surround part
xln = linspace(-N/pd, N/pd, N);                              % u (columns), as f_sg_PhaseHologram2
xlm = linspace(-M/pd, M/pd, M);                              % v (rows)

% planes: targets at one z share the defocus factor; a plane's tilts sum as one matrix product (Ey.' * (c .* Ex))
[zt, ~, grp] = unique(xyzp(:, 3), 'stable');
m.planes = struct('idx', {}, 'z', {}, 'Ex', {}, 'Ey', {}, 'depth', {}, 'radial', {});
for k = 1:numel(zt)
    idx = find(grp == k);
    pl.idx = idx;
    pl.z = zt(k);
    pl.Ex = exp(1i*2*pi*xyzp(idx, 1)*xln);                   % (targets x columns)
    pl.Ey = exp(1i*2*pi*xyzp(idx, 2)*xlm);                   % (targets x rows)
    if zt(k) ~= 0
        pl.depth = exp(1i*zt(k)*1e-6*m.D);
    else
        pl.depth = [];
    end
    pl.radial = m.radial(idx(1));
    m.planes(k) = pl;
end

% focal plane: f_sg_compute_holo_fft's labels; a spot = the pixels within point_size (f_sg_simulate_intensity)
m.x_coord = round(((1:N) - floor(N/2) - 1)/2/N*pd, 2);
m.y_coord = round(((1:M) - floor(M/2) - 1)/2/M*pd, 2);
[X, Y] = meshgrid(m.x_coord, m.y_coord);
m.zs = unique([xyzp(:, 3); 0]);
m.undefocus = cell(numel(m.zs), 1);
for k = 1:numel(m.zs)
    if m.zs(k) ~= 0
        m.undefocus{k} = exp(-1i*m.zs(k)*1e-6*m.D);
    end
end
m.masks = cell(m.n, 1);
m.zero_mask = [];
if strcmp(measure, 'disk')
    for i = 1:m.n
        m.masks{i} = sqrt((X - xyzp(i, 1)).^2 + (Y - xyzp(i, 2)).^2) <= point_size;
    end
    m.zero_mask = sqrt(X.^2 + Y.^2) <= point_size;
end
m.total = M*N*sum(source(:).^2);                             % Parseval: all the light in any focal plane
m.peak_scale = m.total / sum(source(:))^2;                   % |V|^2 -> light; a perfect spot = all of it
a_in = source(~m.outside);
a_out = source(m.outside);
m.scale_in = M*N*sum(a_in.^2) / sum(a_in)^2;                 % pupil and surround are disjoint: their light adds
m.scale_out = 0;
if sum(a_out) > 0
    m.scale_out = M*N*sum(a_out.^2) / sum(a_out)^2;
end
end
