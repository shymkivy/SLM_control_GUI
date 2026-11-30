function out = f_lut_interp_grid(in, interp_fac)
% m x n x k grid -> (m*f-1) x (n*f-1) x k spline, one axis at a time (= interp2 'spline' on a grid);
% an axis with 1 region is kept as is (nothing to interpolate; interp2 crashed on 1-row/1-col grids)
[m, n, ~] = size(in);
out = in;
if m > 1
    out = interp1(linspace(0,1,m), out, linspace(0,1,m*interp_fac-1), 'spline');
end
if n > 1
    out = permute(interp1(linspace(0,1,n), permute(out, [2 1 3]), linspace(0,1,n*interp_fac-1), 'spline'), [2 1 3]);
end
end
