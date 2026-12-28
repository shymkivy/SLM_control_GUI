function [w, th, info] = f_sg_pwo_quasi_newton(m, target, free, w0, th0, variables, max_iter, efficiency_weight, w_floor, loss, scored)
% Bounded quasi-Newton on the within-pattern loss (f_sg_pwo_loss_within) with the model's exact gradient: fmincon SQP
% (BFGS, bounds kept; Optimization Toolbox), the counterpart of Python's SciPy L-BFGS-B (12-23: interior-point with an
% L-BFGS Hessian stalled, e.g. a line of 9 at 0.956 uniformity where SQP and SciPy reach 1.000). `variables`: 'w' (theta
% held), 'theta' (w held) or 'w+theta'. W >= w_floor x the free spots' starting mean weight (keeps every spot alive);
% with every spot free the weights' overall scale doesn't change the hologram, so the result is rescaled to the
% starting sum. `loss`: 'within' (ratios, f_sg_pwo_loss_within) or 'absolute' (energies, f_sg_pwo_loss_absolute,
% across); `scored`: the spots the loss sees (default the free ones; across: the targets, not the dump, which may go to
% weight 0), `target` for those. Port of Python pw_optimizer/solvers.lbfgsb.
if nargin < 9 || isempty(w_floor)
    w_floor = 1e-3;
end
if nargin < 10 || isempty(loss)
    loss = 'within';
end
if nargin < 11 || isempty(scored)
    scored = free;
end
switch loss
    case 'within'
        loss_fn = @f_sg_pwo_loss_within;
    case 'absolute'
        loss_fn = @f_sg_pwo_loss_absolute;
    otherwise
        error('f_sg_pwo_quasi_newton: loss ''%s'': within or absolute', loss);
end
scored = logical(scored(:));
if ~any(strcmp(variables, {'w', 'theta', 'w+theta'}))
    error('f_sg_pwo_quasi_newton: variables ''%s'': w, theta or w+theta', variables);
end
free = logical(free(:));
w0 = w0(:);
th0 = th0(:);
fw = any(strcmp(variables, {'w', 'w+theta'}));
ft = any(strcmp(variables, {'theta', 'w+theta'}));
nf = sum(free);
lo_w = w_floor * mean(w0(free & scored)) * double(scored(free));   % the dump (not scored): bound 0
x0 = [];
lb = [];
if fw
    x0 = [x0; w0(free)];
    lb = [lb; lo_w];
end
if ft
    x0 = [x0; th0(free)];
    lb = [lb; -inf(nf, 1)];
end
x0 = max(x0, lb);                                            % start inside the bounds
opts = optimoptions('fmincon', 'Algorithm', 'sqp', 'SpecifyObjectiveGradient', true, 'MaxIterations', max_iter, ...
                    'Display', 'off');
[x, fval, ~, out] = fmincon(@objective, x0, [], [], [], [], lb, [], [], opts);
if ~isfinite(fval)
    error('f_sg_pwo_quasi_newton: the loss is not a number (a target <= 0?)');
end
[w, th] = unpack(x);
if fw && all(free) && sum(w) > 0                             % held rows (a dump): their ratio to the rest matters
    w = w * sum(w0) / sum(w);
end
info = struct('iterations', out.iterations, 'evaluations', out.funcCount, 'loss', fval, 'message', out.message);

    function [w_, th_] = unpack(x_)
        w_ = w0;
        th_ = th0;
        k_ = 0;
        if fw
            w_(free) = x_(1:nf);
            k_ = nf;
        end
        if ft
            th_(free) = x_(k_+1:k_+nf);
        end
    end

    function [L, g] = objective(x_)
        [w_, th_] = unpack(x_);
        ev = f_sg_pwo_evaluate(m, w_ .* exp(1i*th_));
        [L, dpt] = loss_fn(ev.pt(scored), target, ev.total, efficiency_weight);
        full = zeros(m.n, 1);
        full(scored) = dpt;
        [gw, gt] = f_sg_pwo_gradient(m, ev, full);
        g = [];
        if fw
            g = [g; gw(free)];
        end
        if ft
            g = [g; gt(free)];
        end
    end
end
