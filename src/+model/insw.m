function y = insw(x, vneg, vpos)
%INSW CSMP input switch: y = vneg if x < 0, vpos otherwise.
if x < 0
    y = vneg;
else
    y = vpos;
end
end
