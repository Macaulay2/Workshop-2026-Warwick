
hasConstant = method();
hasConstant (Ideal) := I -> (
    R = ring I;
    isMember()
);

eliminateVariables = method()
eliminateVariables (List, CGBData) := (F, cgbData) -> (
    R := cgbData#"R";
    RtoRFlat := cgbData#"RtoRFlat";
    Gflat := gens gb ideal (RtoRFlat \ F);
    variableBlocks := select(ringOrder R, orderEntry -> first orderEntry =!= Weights);
    cgbData#"RFlattoKU" selectInSubring(#variableBlocks, Gflat)
)

--Algorithm 1 of Comprehensive Systems for Primary
--Decompositions of Parametric Ideals
--by Yuki Ishihara and Kazurhiro Yokoyama


--cgbData := cgbDataFromRings R;
--RFlat := cgbData#"RFlat";
--KU := cgbData#"KU";
--KUtoRFlat := cgbData#"KUtoRFlat";
--RFlattoR := cgbData#"RFlattoR";
--RtoRFlat := cgbData#"RtoRFlat";
--RFlattoKU := cgbData#"RFlattoKU";


--Function to obtain primary decomposition
--and filtered primary decomposition: Q,Q'
filteredPrimDecomp = method();
filteredPrimDecomp (List, List) := (gI, hH) -> (
    I := ideal gI;
    R := ring I; --this should be K[A][X]
    X := gens R;
    H := ideal hH;
    cgbData := cgbDataFromRings R;
    RFlat := cgbData#"RFlat";
    KA := cgbData#"KU";
    KAtoRFlat := cgbData#"KUtoRFlat";
    RtoRFlat := cgbData#"RtoRFlat";
    RFlattoR := cgbData#"RFlattoR";
    newI := ideal RtoRFlat(gI);
    newH := ideal KAtoRFlat(hH);
    if isMember(1, I) or isMember(1, newI + newH) then return {}; -- first check might me superflous in this case
    Q := primaryDecomposition(newI + newH); --this is a minimal primary decomposition
                                            --I think this needs to be decomposed in K[A,X](flat)
                                            --so I defined these two "new" ideals
    groundIdeal := radical(sub(eliminate(X, newI + newH),KA)); 
    Q' := select(Q, (
        q -> (
            radical(sub(eliminate(X, q),KA)) == groundIdeal) 
        )
    );
    Q,Q'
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
    KA := coefficientRing R;
    if isMember(1, I) then return {};
    CPDS := {};
    Iparam := sub(eliminate(X,I) , KA);
    H := primaryDecomposition(radical(Iparam));
    for h in H do (
        hH := gens h;
        Ih := ideal (RtoRFlat(gI) + KAtoRFlat(hH));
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
needsPackage "ComprehensiveGBs"
debug ComprehensiveGBs
--load "comprehensivePDs.m2"
