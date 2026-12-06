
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
filteredPrimDecomp (List, List) := (gI, H) -> (
    I := ideal gI;
    R := ring I;
    X := gens R;
    if isMember(1, I) or isMember(1, I + ideal H) then return {}; -- first check might me superflous in this case
    Q := primaryDecomposition(I + ideal H); --this is a minimal primary decomposition
                                            --I think this needs to be decomposed in K[A,X](flat)
    groundIdeal := radical(eliminateVariables(X, I + ideal H));
    Q' := select(Q, (
        q -> (
            radical(eliminateVariables(X, q)) == groundIdeal)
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
    H := sum(apply(Q / (q -> sub(q, F)), T | {1-sum(T)}, (q,t) -> q*t))
    G := gens gb H;
    needsPackage "ComprehensiveGBs";
    J1 := comprehensiveGBMain(G, Depth => 0); --only keep the N=h
                                              --and then do E+h
);


--Algorithm 1 (not minimal)
feasibleCPDS = method();
feasibleCPDS(List) := (gI)  -> (
    I := ideal gI;
    R := ring I;
    X := gens R;
    CPDS := {};
    H := primaryDecomposition(radical(eliminateVariables(X, I)));
    for h in H do (
      (Q, Q') := filteredPrimDecomp(gI,h);
      Qrest := select(Q, q-> not any (Q', p -> p==q));
      Qrestparam := apply (Qrest, q -> eliminateVariables(X,q));
      J1:=strataFromFilteredPD (gI,Q);
      J := intersect(J1,Qrestparam); --this is the J from Prop 3.11
      seg:= (h,J,Q);
      CPDS:= seg;
      );
    CPDS

    )

