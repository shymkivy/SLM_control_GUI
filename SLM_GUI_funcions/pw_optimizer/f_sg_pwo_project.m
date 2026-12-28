function T = f_sg_pwo_project(m, Mq)
% T_k = sum_q Mq(q) exp(1i*phi_k(q)) for every spot k (its hologram's field, the pupil rule included): per plane one
% matrix product, as f_sg_pwo_field. Port of Python SpotModel._project.
T = zeros(m.n, 1);
for k = 1:numel(m.planes)
    pl = m.planes(k);
    Mz = Mq;
    if ~isempty(pl.depth)
        Mz = Mq .* pl.depth;
    end
    if pl.radial
        Mz(m.outside) = 0;
        T(pl.idx) = T(pl.idx) + sum(Mq(m.outside));          % outside the pupil each of them is e^{i0} = 1
    end
    T(pl.idx) = T(pl.idx) + sum((pl.Ey * Mz) .* pl.Ex, 2);
end
end
