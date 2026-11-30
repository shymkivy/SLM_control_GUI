function [Z_nm, n, m] = f_sg_zernike_pol(rho, theta, n, m)

[SLMm, SLMn] = size(rho);
% m = -1;
% n = 3;

% an invalid mode is broken input (a corrupt Zernike table): stop, never apply another mode instead
if n < 0 || abs(m) > n || mod(n - abs(m), 2) ~= 0 || n ~= round(n) || m ~= round(m)
   error('Invalid Zernike mode n=%g, m=%g: need integers with n >= 0, |m| <= n and n - |m| even', n, m);
end

m_p = abs(m);

k_max = (n-m_p)/2;

R = zeros(SLMm, SLMn,k_max+1);

for k = 0:k_max
    R(:,:,k+1) = ((-1)^k*factorial(n-k))/(factorial(k)*factorial((n+m_p)/2-k)*factorial((n-m_p)/2 - k))*rho.^(n-2*k);
end

R_nm = sum(R,3);

if m > 0
    Z_nm = R_nm .* cos(m_p*theta);
elseif m < 0
    Z_nm = R_nm .* sin(m_p*theta);
else
    Z_nm = R_nm;
end

end