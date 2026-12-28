function [loss, grad] = f_sg_pwo_loss_within(pt, target, total, efficiency_weight)
% Within a pattern only the ratios matter: the spread of r = log(pt ./ target) about its mean, sum((r - mean(r)).^2),
% 0 when every spot has exactly its share; optional - efficiency_weight * log(efficiency) (keeps light in the spots).
% Returns the loss and dloss/dpt. Port of Python pw_optimizer/objective.within_loss.
pt = pt(:);
target = target(:);
p = pt + 1e-12 * max(mean(pt), 1e-12);
r = log(p ./ target);
d = r - mean(r);
loss = sum(d .* d);
grad = 2 * d ./ p;                                           % the mean term's derivative sums to 0
if efficiency_weight
    s = sum(p);
    loss = loss - efficiency_weight * log(s / total);
    grad = grad - efficiency_weight / s;
end
end
