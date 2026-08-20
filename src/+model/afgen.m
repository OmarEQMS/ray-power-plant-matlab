function y = afgen(xs, ys, x)
%AFGEN CSMP arbitrary function generator: piecewise-linear interpolation
%   with end-value clamping outside the table range.
if x <= xs(1)
    y = ys(1);
elseif x >= xs(end)
    y = ys(end);
else
    y = interp1(xs, ys, x, 'linear');
end
end
