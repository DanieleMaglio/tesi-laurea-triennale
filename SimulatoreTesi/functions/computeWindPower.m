function Pwind = computeWindPower(v, Pr, vcin, vr, vcout)


    Pwind = zeros(size(v));

    for i = 1:length(v)
        if v(i) < vcin || v(i) > vcout
            Pwind(i) = 0;
        elseif v(i) >= vcin && v(i) < vr
            Pwind(i) = Pr * (v(i) - vcin) / (vr - vcin);
        else
            Pwind(i) = Pr;
        end
    end

    Pwind(isnan(Pwind)) = 0;
end
