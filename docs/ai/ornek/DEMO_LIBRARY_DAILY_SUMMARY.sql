-- Uydurma ornek: bir kutuphanenin gunluk odunc ozeti.
-- Tablolar, paketler, kodlar ve degerler gercek degildir; hicbir sistemden alinmamistir.
DECLARE

  L_RUN_DATE    NUMBER(8);
  L_DATA_DATE   DATE;
  L_BRANCH_LIST sys.odcivarchar2list;
  L_LATE_FEE    NUMBER(5, 2);
  L_ROW_COUNT   NUMBER;

BEGIN

  L_BRANCH_LIST := sys.odcivarchar2list('MERKEZ', 'SAHIL', 'TEPE');
  L_LATE_FEE    := 2.50;
  L_RUN_DATE    := DEMO_LIB.FN_GET_RUN_DATE;
  L_DATA_DATE   := TO_DATE(L_RUN_DATE, 'YYYYMMDD');

  DEMO_LIB.PKG_MAINT.TRUNCATE_TABLE('DEMO_RPT.STG_LIBRARY_DAILY_SUMMARY');

  COMMIT;

  DEMO_LIB.PKG_MAINT.ENABLE_PARALLEL_DML;

  INSERT /*+ APPEND PARALLEL(8) */
  INTO DEMO_RPT.STG_LIBRARY_DAILY_SUMMARY
    (LOAD_TIME,
     DATA_DATE,
     BRANCH_CODE,
     MEMBER_TYPE,
     LOAN_COUNT,
     LATE_COUNT,
     LATE_FEE_TOTAL)
    SELECT SYSDATE,
           L_DATA_DATE,
           L.BRANCH_CODE,
           M.MEMBER_TYPE,
           COUNT(*),
           SUM(CASE
                 WHEN L.RETURN_DATE > L.DUE_DATE THEN
                  1
                 ELSE
                  0
               END),
           SUM(CASE
                 WHEN L.RETURN_DATE > L.DUE_DATE THEN
                  (L.RETURN_DATE - L.DUE_DATE) * L_LATE_FEE
                 ELSE
                  0
               END)
      FROM DEMO_LIB.BOOK_LOAN L
      JOIN DEMO_LIB.MEMBER M
        ON M.MEMBER_ID = L.MEMBER_ID
     WHERE L.LOAN_DATE = L_DATA_DATE
       AND L.BRANCH_CODE IN
           (SELECT column_value FROM TABLE(L_BRANCH_LIST))
     GROUP BY L.BRANCH_CODE, M.MEMBER_TYPE;

  COMMIT;

  SELECT COUNT(*)
    INTO L_ROW_COUNT
    FROM DEMO_RPT.STG_LIBRARY_DAILY_SUMMARY
   WHERE DATA_DATE = L_DATA_DATE;

  IF L_ROW_COUNT > 0 THEN
    UPDATE DEMO_RPT.LIBRARY_LOAD_LOG
       SET LAST_DATA_DATE = L_DATA_DATE,
           LAST_ROW_COUNT = L_ROW_COUNT,
           UPDATED_AT     = SYSDATE
     WHERE LOAD_NAME = 'LIBRARY_DAILY_SUMMARY';
  END IF;

  COMMIT;

END;
