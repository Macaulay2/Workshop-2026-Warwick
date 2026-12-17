

needsPackage "ComprehensiveGBs"
debug ComprehensiveGBs
--load "comprehensivePDs.m2"

hasConstant = method();
hasConstant (Ideal) := I -> (
    R = ring I;
    isMember()
);


--Algorithm 1 of Comprehensive Systems for Primary
--Decompositions of Parametric Ideals
--by Yuki Ishihara and Kazurhiro Yokoyama



--Function to obtain primary decomposition
--and filtered primary decomposition: Q,Q'
filteredPrimDecomp = method();
filteredPrimDecomp (List, List) := (gI, hH) -> (
    I := ideal gI;
    R := ring I; --this should be K[A][X]
    X := gens R;
    cgbData := cgbDataFromRings R;
    RFlat := cgbData#"RFlat";
    KA := cgbData#"KU";
    KAtoRFlat := cgbData#"KUtoRFlat";
    RtoRFlat := cgbData#"RtoRFlat";
    RFlattoR := cgbData#"RFlattoR";
    RFlattoKA := cgbData#"RFlattoKU";
    if #hH == 0 then hH = {0_KA};
    XFlat := RtoRFlat \ X;
    IFlat := ideal (RtoRFlat \ gI) + ideal( KAtoRFlat \ hH);
    if IFlat == 1 then return ({},{});
    Q := primaryDecomposition(IFlat); --this is a minimal primary decomposition
                                            --I think this needs to be decomposed in K[A,X](flat)
    groundIdeal := radical( RFlattoKA (eliminate(XFlat, IFlat))); 
    Q' := select(Q, (
        q -> (
            radical( RFlattoKA (eliminate(XFlat, q))) == groundIdeal) 
        )
    );
    (Q,Q')
);


--Function to obtain the ideal J1
--from Prop 3.11.
strataFromFilteredPD = method();
strataFromFilteredPD (List, List) := (gI, Q) -> (
    I := ideal gI;
    R := ring I;
    F := QQ[t_1..t_((length Q)-1), gens R, gens coefficientRing R];
    T := (gens F)_{0..((length Q)-2)};
    H := sum(apply(Q / (q -> sub(q, F)), T | {1-sum(T)}, (q,t) -> q*t));
    G := gens gb H;
    HA := eliminate(X|T, H);
    L := first comprehensiveGBMain(G,HA, Depth => 0);
    J1 := first L_1;
    J1
);


--Algorithm 1 (not minimal)
feasibleCPDS = method();
feasibleCPDS(List) := (gI)  -> (
    I := ideal gI;
    R := ring I; --here we are thinking of I in K[A][X],
                 --and in the paper they use I in K[A,X]
    X := gens R;
    cgbData := cgbDataFromRings R;
    RFlat := cgbData#"RFlat";
    KA := cgbData#"KU";
    KAtoRFlat := cgbData#"KUtoRFlat";
    RtoRFlat := cgbData#"RtoRFlat";
    RFlattoR := cgbData#"RFlattoR";
    RFlattoKA := cgbData#"RFlattoKU";
    newI := ideal(RtoRFlat \ gI);
    if isMember(1, I) then return {};
    CPDS := {};
    Iparam := RFlattoKA eliminate(RtoRFlat \ X,newI);
    H := primaryDecomposition(radical(Iparam));
    for h in H do (
        hH := h_*;
        Ih := newI + KAtoRFlat h;
        if Ih == 1 then continue; 
        (Q, Q') := filteredPrimDecomp(gI,hH);
        Qrest := select(Q, q-> not any (Q', p -> p==q));
        Qrestparam := apply (Qrest, q -> sub(eliminate(X,q),KA));--this should be sub/lift to K[A]
        J1 := strataFromFilteredPD (gI,Q);
        J := intersect(J1 , Qrestparam); --this is the J from Prop 3.11
        seg := (h,J,Q);
        --CPDS = CPDS | {seg} | feasibleCPDS(generators of I + J); 
        );
    CPDS
);

