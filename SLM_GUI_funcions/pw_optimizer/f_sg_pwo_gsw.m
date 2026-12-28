function [w, th, trace] = f_sg_pwo_gsw(m, target, free, w0, th0, max_iter, seed)
% Weighted Gerchberg-Saxton on the spots (Di Leonardo, Ianni & Ruocco 2007), the superposition kept: each free spot's
% phase follows the field it gets (arg V) and its weight is scaled by mean(|V|./sqrt(target)) / (|V_k|/sqrt(target_k)).
% All theta = 0 is a symmetric point (a centred pattern's field is real): theta then starts random from `seed`.
% Held rows (a dump) unchanged. Port of Python pw_optimizer/solvers.gsw.
free = logical(free(:));
w = w0(:);
th = th0(:);
if all(abs(th(free)) < 1e-12)
    rs = RandStream('mt19937ar', 'Seed', seed);
    th(free) = 2*pi*rand(rs, sum(free), 1);
end
a = sqrt(target(:));
trace = zeros(max_iter, 1);
for it = 1:max_iter
    V = f_sg_pwo_spot_fields(m, f_sg_pwo_slm_phase(m, w .* exp(1i*th)));
    V = V(free);
    r = abs(V) ./ a;
    trace(it) = std(r, 1) / mean(r);
    w(free) = w(free) * mean(r) ./ max(r, 1e-12 * mean(r));
    th(free) = angle(V);
end
if all(free) && sum(w) > 0
    w = w * sum(w0) / sum(w);
end
end
