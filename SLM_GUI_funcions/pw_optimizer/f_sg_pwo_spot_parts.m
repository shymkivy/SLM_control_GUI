function [v_in, v_out] = f_sg_pwo_spot_parts(m, x)
% Each spot's centre field from the SLM field x (beam .* exp(1i*phase)) with the spot's true wave (tilt + defocus),
% over the pupil (v_in) and over its surround (v_out): sum_q x(q) exp(-1i*phi_k(q)). Port of Python SpotModel._spot_parts.
t_in = zeros(m.n, 1);
t_out = zeros(m.n, 1);
Mq = conj(x);
for k = 1:numel(m.planes)
    pl = m.planes(k);
    Mz = Mq;
    if ~isempty(pl.depth)
        Mz = Mq .* pl.depth;
    end
    inside = Mz;
    inside(m.outside) = 0;
    outer = Mz;
    outer(~m.outside) = 0;
    t_in(pl.idx) = sum((pl.Ey * inside) .* pl.Ex, 2);
    t_out(pl.idx) = sum((pl.Ey * outer) .* pl.Ex, 2);
end
v_in = conj(t_in);
v_out = conj(t_out);
end
