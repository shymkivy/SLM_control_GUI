function S = f_sg_pwo_field(m, c)
% S = sum_i c_i exp(1i*phi_i): per plane its tilts summed times its depth factor; targets with depth are 1 (phase 0)
% outside the pupil (the pupil rule of f_sg_xyz_gen_SLM_phase). Port of Python SpotModel.field.
c = c(:);
S = zeros(size(m.D));
for k = 1:numel(m.planes)
    pl = m.planes(k);
    plane = pl.Ey.' * (c(pl.idx) .* pl.Ex);
    if ~isempty(pl.depth)
        plane = plane .* pl.depth;
    end
    if pl.radial
        plane(m.outside) = sum(c(pl.idx));
    end
    S = S + plane;
end
end
