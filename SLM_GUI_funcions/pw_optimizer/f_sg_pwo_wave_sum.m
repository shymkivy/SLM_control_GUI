function S = f_sg_pwo_wave_sum(m, b)
% sum_k b_k exp(1i*phi_k(q)) with each spot's true wave (tilt + defocus) on every pixel: the centre-field measure's
% adjoint (f_sg_pwo_field instead puts the hologram's flat outside phase there). Port of Python SpotModel._wave_sum.
b = b(:);
S = zeros(size(m.D));
for k = 1:numel(m.planes)
    pl = m.planes(k);
    plane = pl.Ey.' * (b(pl.idx) .* pl.Ex);
    if ~isempty(pl.depth)
        plane = plane .* pl.depth;
    end
    S = S + plane;
end
end
