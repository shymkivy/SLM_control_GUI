function [W, theta] = f_sg_w_nonneg(W, theta)
% An optimizer's W as the table stores it: W >= 0. A negative W (Basic, its M2: no positivity) is the same field as
% |W| with the spot's phase + pi; uploads / scans refuse W < 0 (f_sg_table_weights). theta: the rows' phases (rad).
W = W(:);
theta = theta(:);
neg = W < 0;
W(neg) = -W(neg);
theta(neg) = angle(exp(1i * (theta(neg) + pi)));
end
