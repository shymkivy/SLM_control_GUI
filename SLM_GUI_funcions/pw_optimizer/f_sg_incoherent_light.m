function pt = f_sg_incoherent_light(reg1, xyzp, shares, source, zero_outside, two_photon)
% Each spot's light without simulating the hologram (EI Method 'Incoherent'; port of Python
% pw_optimizer/model.incoherent_light): the spots' light added without their interference (of |sum E_k|^2 only
% sum |E_k|^2 is kept): its share of the light (shares = W^2, normalised here) x the light a lone spot gets from its
% aperture (f_sg_incoherent_aperture) x pi/4 with 2 or more spots (a phase-only superposition's average efficiency).
% Blind to interference: right for random patterns (~5-10 %), wrong for grids and lines (0.1-3x).
% two_photon: light^2 x the spot's int(I^2)/(int I)^2 (f_sg_pwo_two_photon_factor). Same units as the Centre field.
s = shares(:);
if numel(s) ~= size(xyzp, 1)
    error('Incoherent estimate: %d shares for %d spots', numel(s), size(xyzp, 1));
end
if any(~isfinite(s)) || any(s < 0) || ~(sum(s) > 0)
    error('Incoherent estimate: the weights must be >= 0 and not all 0');
end
[ap, total] = f_sg_incoherent_aperture(reg1, xyzp, source, zero_outside);
eff = 1;
if numel(s) > 1
    eff = pi / 4;
end
pt = total * (s / sum(s)) .* ap * eff;
if two_photon
    m.source = source;
    m.outside = ~reg1.pupil_mask;
    m.n = numel(s);
    m.pupil_aperture = abs(xyzp(:, 3)) > 1e-9 | logical(zero_outside);
    pt = pt .^ 2 .* f_sg_pwo_two_photon_factor(m);
end
end
