function [loss, grad] = f_sg_pwo_loss_absolute(pt, target, ~, ~)
% Across patterns: every scored spot to its absolute energy (level x I_targ), relative squared error
% sum(((pt - t)./t).^2) and dloss/dpt (the dump spot is not scored: it takes what is left). The unused arguments keep
% f_sg_pwo_loss_within's signature. Port of Python pw_optimizer/objective.absolute_loss.
pt = pt(:);
t = target(:);
d = (pt - t) ./ t;
loss = sum(d .* d);
grad = 2 * d ./ t;
end
