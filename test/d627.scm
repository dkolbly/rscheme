(check #t (> (expt 2 30) 100))
(check #t (> (expt 2.0 30) 100))
(check #t (> (expt 2 30.0) 100))
(check #t (> (expt 2.0 30.0) 100))

(check 1024 (expt 2 10))
(check 1024.0 (expt 2 10.0))
