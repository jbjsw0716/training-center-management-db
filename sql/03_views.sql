------------------------------------------------------------------------------
-- 뷰 목록
--   [기초]   1 vwAttendance          출결 상세 (근태 자동판정)

--   [관리자] 2 vwTeacherList         교사 명단 + 강의가능과목
--            3 vwTeacherSchedule     교사별 배정 과목 + 강의진행여부
--            4 vwOpenCurriculumStatus 개설과정 현황
--            5 vwOpenSubjectDetail   개설과목 상세
--            6 vwStudentList         교육생 명단 + 수강횟수
--            7 vwStudentCourse       교육생별 수강 이력
--            8 vwSubjectStatus       과목별 배점·성적등록·시험문제 여부
--            9 vwScoreBySubject      과목별 성적
--           10 vwScoreByStudent      교육생 개인별 성적
--           11 vwAttendanceSummary   교육생별 출결 집계
--           12 vwAttendanceMonthly   월별 출결 집계

--   [부가]  13 vwApplicant           지원자 면접·선발 현황
--           14 vwCounselLog          상담일지
--           15 vwBookDistribution    교재 배부 현황
--           16 vwEmployment          취업·고용보험 현황
--           17 vwJobSeekActivity     취업 활동 내역
--           18 vwTeacherEvaluation   교사 평가 결과

--   [통계]  19 vwCompletionRate      과정별 수료율
--           20 vwEmploymentRate      과정별 취업률
--           21 vwFinalScore          최종 성적 + 과목 내 석차
------------------------------------------------------------------------------


------------------------------------------------------------------------------
-- 1. vwAttendance  -  출결 상세
--
--   근태 상황을 구분할 수 있어야 한다 (정상·지각·조퇴·외출·병가·기타)
--
--   attendance 는 출퇴근 "시각" 만 저장하고 근태상황은 저장하지 않는다.
--   "출퇴근 시각으로 자동 판정" 조건으로, 상태를 따로 저장하면 시각과 어긋날 수 있기 때문에 조회할 때 계산한다.
--
--   판정 규칙은 0번부터 순서대로 먼저 걸리는 것을 적용한다.
--     0) 수동 지정(외출·병가·기타)이 있으면 그것이 우선한다
--     1) 출근 기록이 없으면                              결석(A)
--     2) 출근이 14:00 을 넘기면                           결석(A)
--     3) 퇴근 기록이 없거나 18:00 을 넘겨 기록하면        결석(A)
--     4) 퇴근이 12:50 이전이면                            결석(A)
--     5) 출근 09:10 이전  +  퇴근 17:50 ~ 18:00   ->     정상(P)
--     6) 출근 09:10 이전  +  퇴근 12:50 ~ 17:50   ->     조퇴(E)
--     7) 출근 09:10~14:00 +  퇴근 17:50 ~ 18:00   ->     지각(L)
--     8) 출근 09:10~14:00 +  퇴근 12:50 ~ 17:50   ->     결석(A)  (지각 후 조퇴)
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwAttendance AS
SELECT
    a.registerNum                        AS 수강등록번호,
    r.openCurriculumNum                  AS 개설과정번호,
    ac.userName                          AS 교육생명,
    c.curriculumName                     AS 과정명,
    cr.classroomName                     AS 강의실,
    TO_CHAR(a.attendDate, 'YYYY-MM-DD')  AS 출결일,
    TO_CHAR(a.attendDate, 'YYYY')        AS 연도,
    TO_CHAR(a.attendDate, 'YYYY-MM')     AS 연월,
    TO_CHAR(a.attendDate - MOD(TRUNC(a.attendDate) - DATE '2025-01-06', 7), 'YYYY-MM-DD') AS 주,
    TO_CHAR(a.attendDate, 'DY')          AS 요일,
    TO_CHAR(a.checkInTime,  'HH24:MI')   AS 출근시각,
    TO_CHAR(a.checkOutTime, 'HH24:MI')   AS 퇴근시각,
    s.statusCode                         AS 근태코드,
    s.statusName                         AS 근태상황,
    CASE WHEN a.manualStatusCode IS NULL THEN '자동' ELSE '수동' END AS 판정방법
FROM attendance a
     INNER JOIN registerStudent  r  ON r.registerNum        = a.registerNum
     INNER JOIN account          ac ON ac.accountNum        = r.studentNum
     INNER JOIN openCurriculum   oc ON oc.openCurriculumNum = r.openCurriculumNum
     INNER JOIN curriculum       c  ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN classroom        cr ON cr.classroomNum      = oc.classroomNum
     INNER JOIN attendanceStatus s  ON s.statusCode =
         NVL(a.manualStatusCode,
             CASE
                  -- 1) 출근 기록 없음
                  WHEN a.checkInTime IS NULL                        THEN 'A'
                  -- 2) 출근이 14:00 을 넘김
                  WHEN TO_CHAR(a.checkInTime,  'HH24MI') > '1400'   THEN 'A'
                  -- 3) 퇴근 기록이 없거나 18:00 을 넘겨 기록
                  WHEN a.checkOutTime IS NULL                       THEN 'A'
                  WHEN TO_CHAR(a.checkOutTime, 'HH24MI') > '1800'   THEN 'A'
                  -- 4) 퇴근이 12:50 이전
                  WHEN TO_CHAR(a.checkOutTime, 'HH24MI') < '1250'   THEN 'A'
                  -- 5) 정시 출근 + 정시 퇴근
                  WHEN TO_CHAR(a.checkInTime,  'HH24MI') < '0910'
                   AND TO_CHAR(a.checkOutTime, 'HH24MI') >= '1750'  THEN 'P'
                  -- 6) 정시 출근 + 이른 퇴근
                  WHEN TO_CHAR(a.checkInTime,  'HH24MI') < '0910'   THEN 'E'
                  -- 7) 늦은 출근 + 정시 퇴근
                  WHEN TO_CHAR(a.checkOutTime, 'HH24MI') >= '1750'  THEN 'L'
                  -- 8) 늦은 출근 + 이른 퇴근 (지각 후 조퇴)
                  ELSE 'A' END);

------------------------------------------------------------------------------
-- 2. vwTeacherList  -  교사 명단 + 강의가능과목
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwTeacherList AS
SELECT
    t.teacherNum        AS 교사번호,
    ac.userName         AS 교사명,
    ac.residentNum      AS 주민번호뒷자리,
    ac.tel              AS 전화번호,
    s.subjectNum        AS 과목번호,
    s.subjectName       AS 강의가능과목
FROM teacher t
     INNER JOIN account          ac ON ac.accountNum = t.teacherNum
     INNER JOIN teachableSubject ts ON ts.teacherNum = t.teacherNum
     INNER JOIN subject          s  ON s.subjectNum  = ts.subjectNum;

------------------------------------------------------------------------------
-- 3. vwTeacherSchedule  -  교사별 배정 과목 + 강의진행여부
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwTeacherSchedule AS
SELECT
    os.teacherNum                             AS 교사번호,
    ac.userName                               AS 교사명,
    os.openSubjectNum                         AS 과목번호,
    s.subjectName                             AS 과목명,
    TO_CHAR(os.subjectStartDate, 'YYYY-MM-DD') AS 과목시작일,
    TO_CHAR(os.subjectEndDate,   'YYYY-MM-DD') AS 과목종료일,
    oc.openCurriculumNum                      AS 개설과정번호,
    c.curriculumName                          AS 과정명,
    TO_CHAR(oc.curriculumStartDate, 'YYYY-MM-DD') AS 과정시작일,
    TO_CHAR(oc.curriculumEndDate,   'YYYY-MM-DD') AS 과정종료일,
    cr.classroomName                          AS 강의실,
    b.bookName                                AS 교재명,
    CASE WHEN TRUNC(SYSDATE) <  os.subjectStartDate THEN '강의 예정'
         WHEN TRUNC(SYSDATE) <= os.subjectEndDate   THEN '강의중'
         ELSE '강의 종료' END                  AS 강의진행여부,
    (SELECT COUNT(*) FROM registerStudent r
      WHERE r.openCurriculumNum = oc.openCurriculumNum) AS 교육생등록인원
FROM openSubject os
     INNER JOIN account        ac ON ac.accountNum        = os.teacherNum
     INNER JOIN subject        s  ON s.subjectNum         = os.subjectNum
     INNER JOIN openCurriculum oc ON oc.openCurriculumNum = os.openCurriculumNum
     INNER JOIN curriculum     c  ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN classroom      cr ON cr.classroomNum      = oc.classroomNum
     LEFT OUTER JOIN openSubjectBook osb ON osb.openSubjectNum = os.openSubjectNum
     LEFT OUTER JOIN book          b   ON b.bookNum           = osb.bookNum;

------------------------------------------------------------------------------
-- 4. vwOpenCurriculumStatus  -  개설과정 현황
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwOpenCurriculumStatus AS
SELECT
    oc.openCurriculumNum                          AS 개설과정번호,
    c.curriculumName                              AS 개설과정명,
    TO_CHAR(oc.curriculumStartDate, 'YYYY-MM-DD') AS 과정시작일,
    TO_CHAR(oc.curriculumEndDate,   'YYYY-MM-DD') AS 과정종료일,
    c.standardMonths                              AS 기준개월수,
    cr.classroomName                              AS 강의실명,
    cr.capacity                                   AS 정원,
    (SELECT COUNT(*) FROM openSubject os
      WHERE os.openCurriculumNum = oc.openCurriculumNum)     AS 개설과목수,
    CASE WHEN (SELECT COUNT(*) FROM openSubject os
                WHERE os.openCurriculumNum = oc.openCurriculumNum) = 0
         THEN 'N' ELSE 'Y' END                    AS 개설과목등록여부,
    (SELECT COUNT(*) FROM registerStudent r
      WHERE r.openCurriculumNum = oc.openCurriculumNum)      AS 교육생등록인원,
    CASE WHEN TRUNC(SYSDATE) <  oc.curriculumStartDate THEN '개강 예정'
         WHEN TRUNC(SYSDATE) <= oc.curriculumEndDate   THEN '진행중'
         ELSE '종료' END                          AS 진행여부
FROM openCurriculum oc
     INNER JOIN curriculum c  ON c.curriculumNum  = oc.curriculumNum
     INNER JOIN classroom  cr ON cr.classroomNum  = oc.classroomNum;

------------------------------------------------------------------------------
-- 5. vwOpenSubjectDetail  -  개설과목 상세
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwOpenSubjectDetail AS
SELECT
    os.openSubjectNum                             AS 과목번호,
    oc.openCurriculumNum                          AS 개설과정번호,
    c.curriculumName                              AS 과정명,
    TO_CHAR(oc.curriculumStartDate, 'YYYY-MM-DD') AS 과정시작일,
    TO_CHAR(oc.curriculumEndDate,   'YYYY-MM-DD') AS 과정종료일,
    cr.classroomName                              AS 강의실,
    s.subjectName                                 AS 과목명,
    TO_CHAR(os.subjectStartDate, 'YYYY-MM-DD')    AS 과목시작일,
    TO_CHAR(os.subjectEndDate,   'YYYY-MM-DD')    AS 과목종료일,
    b.bookName                                    AS 교재명,
    b.publisherName                               AS 출판사명,
    ac.userName                                   AS 교사명,
    os.attendancePoint                            AS 출결배점,
    os.writtenPoint                               AS 필기배점,
    os.practicalPoint                             AS 실기배점
FROM openSubject os
     INNER JOIN openCurriculum oc ON oc.openCurriculumNum = os.openCurriculumNum
     INNER JOIN curriculum     c  ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN classroom      cr ON cr.classroomNum      = oc.classroomNum
     INNER JOIN subject        s  ON s.subjectNum         = os.subjectNum
     INNER JOIN account        ac ON ac.accountNum        = os.teacherNum
     LEFT OUTER JOIN openSubjectBook osb ON osb.openSubjectNum = os.openSubjectNum
     LEFT OUTER JOIN book          b   ON b.bookNum           = osb.bookNum;

------------------------------------------------------------------------------
-- 6. vwStudentList  -  교육생 명단 + 수강횟수
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwStudentList AS
SELECT
    st.studentNum                                  AS 교육생번호,
    ac.userName                                    AS 교육생명,
    ac.residentNum                                 AS 주민번호뒷자리,
    ac.tel                                         AS 전화번호,
    TO_CHAR(st.dateOfRegistration, 'YYYY-MM-DD')   AS 등록일,
    (SELECT COUNT(*) FROM registerStudent r
      WHERE r.studentNum = st.studentNum)          AS 수강횟수,
    (SELECT COUNT(*) FROM registerStudent r
      WHERE r.studentNum = st.studentNum
        AND r.completionCode = 'R')                AS 수강중,
    (SELECT COUNT(*) FROM registerStudent r
      WHERE r.studentNum = st.studentNum
        AND r.completionCode = 'C')                AS 수료
FROM student st
     INNER JOIN account ac ON ac.accountNum = st.studentNum;

------------------------------------------------------------------------------
-- 7. vwStudentCourse  -  교육생별 수강 이력
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwStudentCourse AS
SELECT
    r.studentNum                                  AS 교육생번호,
    ac.userName                                   AS 교육생명,
    r.registerNum                                 AS 수강등록번호,
    oc.openCurriculumNum                          AS 개설과정번호,
    c.curriculumName                              AS 과정명,
    TO_CHAR(oc.curriculumStartDate, 'YYYY-MM-DD') AS 과정시작일,
    TO_CHAR(oc.curriculumEndDate,   'YYYY-MM-DD') AS 과정종료일,
    cr.classroomName                              AS 강의실,
    TO_CHAR(r.registerDate, 'YYYY-MM-DD')         AS 등록일,
    cs.completionName                             AS 수료구분,
    TO_CHAR(r.completionDate, 'YYYY')             AS 수료연도,
    TO_CHAR(r.completionDate, 'YYYY-MM')          AS 수료연월,
    TO_CHAR(r.completionDate - MOD(TRUNC(r.completionDate) - DATE '2025-01-06', 7), 'YYYY-MM-DD') AS 수료주,
    TO_CHAR(r.completionDate, 'YYYY-MM-DD')       AS 수료중도탈락일
FROM registerStudent r
     INNER JOIN account          ac ON ac.accountNum        = r.studentNum
     INNER JOIN openCurriculum   oc ON oc.openCurriculumNum = r.openCurriculumNum
     INNER JOIN curriculum       c  ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN classroom        cr ON cr.classroomNum      = oc.classroomNum
     INNER JOIN completionStatus cs ON cs.completionCode    = r.completionCode;

------------------------------------------------------------------------------
-- 8. vwSubjectStatus  -  과목별 배점·성적등록·시험문제 여부
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwSubjectStatus AS
SELECT
    os.openSubjectNum                          AS 과목번호,
    c.curriculumName                           AS 과정명,
    cr.classroomName                           AS 강의실,
    s.subjectName                              AS 과목명,
    TO_CHAR(os.subjectStartDate, 'YYYY-MM-DD') AS 과목시작일,
    TO_CHAR(os.subjectEndDate,   'YYYY-MM-DD') AS 과목종료일,
    ac.userName                                AS 교사명,
    os.attendancePoint                         AS 출결배점,
    os.writtenPoint                            AS 필기배점,
    os.practicalPoint                          AS 실기배점,
    NVL2(os.attendancePoint, 'Y', 'N')         AS 배점등록여부,
    (SELECT COUNT(*) FROM registerStudent r
      WHERE r.openCurriculumNum = os.openCurriculumNum
        AND (r.completionCode <> 'D'
             OR r.completionDate >= os.subjectEndDate)) AS 성적대상인원,
    (SELECT COUNT(*) FROM studentScore sc
      WHERE sc.openSubjectNum = os.openSubjectNum) AS 성적등록인원,
    CASE WHEN (SELECT COUNT(*) FROM studentScore sc
                WHERE sc.openSubjectNum = os.openSubjectNum) = 0 THEN 'N'
         WHEN (SELECT COUNT(*) FROM studentScore sc
                WHERE sc.openSubjectNum = os.openSubjectNum)
            < (SELECT COUNT(*) FROM registerStudent r
                WHERE r.openCurriculumNum = os.openCurriculumNum
                  AND (r.completionCode <> 'D'
                       OR r.completionDate >= os.subjectEndDate)) THEN '일부'
         ELSE 'Y' END                          AS 성적등록여부,
    (SELECT COUNT(*) FROM exam e
      WHERE e.openSubjectNum = os.openSubjectNum
        AND e.questionFileName IS NOT NULL)    AS 시험문제등록수
FROM openSubject os
     INNER JOIN openCurriculum oc ON oc.openCurriculumNum = os.openCurriculumNum
     INNER JOIN curriculum     c  ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN classroom      cr ON cr.classroomNum      = oc.classroomNum
     INNER JOIN subject        s  ON s.subjectNum         = os.subjectNum
     INNER JOIN account        ac ON ac.accountNum        = os.teacherNum;


------------------------------------------------------------------------------
-- 9. vwScoreBySubject  -  과목별 성적
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwScoreBySubject AS
SELECT
    os.openSubjectNum                             AS 과목번호,
    c.curriculumName                              AS 과정명,
    TO_CHAR(oc.curriculumStartDate, 'YYYY-MM-DD') AS 과정시작일,
    TO_CHAR(oc.curriculumEndDate,   'YYYY-MM-DD') AS 과정종료일,
    cr.classroomName                              AS 강의실명,
    s.subjectName                                 AS 과목명,
    tac.userName                                  AS 교사명,
    b.bookName                                    AS 교재명,
    r.registerNum                                 AS 수강등록번호,
    sac.userName                                  AS 교육생명,
    sac.residentNum                               AS 주민번호뒷자리,
    cs.completionName                             AS 수료구분,
    TO_CHAR(r.completionDate, 'YYYY')             AS 수료연도,
    TO_CHAR(r.completionDate, 'YYYY-MM')          AS 수료연월,
    TO_CHAR(r.completionDate - MOD(TRUNC(r.completionDate) - DATE '2025-01-06', 7), 'YYYY-MM-DD') AS 수료주,
    TO_CHAR(r.completionDate, 'YYYY-MM-DD')       AS 수료중도탈락일,
    os.attendancePoint                            AS 출결배점,
    os.writtenPoint                               AS 필기배점,
    os.practicalPoint                             AS 실기배점,
    sc.attendanceScore                            AS 출결점수,
    sc.writtenScore                               AS 필기점수,
    sc.practicalScore                             AS 실기점수
FROM openSubject os
     INNER JOIN openCurriculum   oc  ON oc.openCurriculumNum = os.openCurriculumNum
     INNER JOIN curriculum       c   ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN classroom        cr  ON cr.classroomNum      = oc.classroomNum
     INNER JOIN subject          s   ON s.subjectNum         = os.subjectNum
     INNER JOIN account          tac ON tac.accountNum       = os.teacherNum
     INNER JOIN registerStudent  r   ON r.openCurriculumNum  = os.openCurriculumNum
     INNER JOIN account          sac ON sac.accountNum       = r.studentNum
     INNER JOIN completionStatus cs  ON cs.completionCode    = r.completionCode
     LEFT OUTER JOIN openSubjectBook osb ON osb.openSubjectNum = os.openSubjectNum
     LEFT OUTER JOIN book            b   ON b.bookNum          = osb.bookNum
     LEFT OUTER JOIN studentScore    sc  ON sc.openSubjectNum  = os.openSubjectNum
                                        AND sc.registerNum     = r.registerNum;

------------------------------------------------------------------------------
-- 10. vwScoreByStudent  -  교육생 개인별 성적
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwScoreByStudent AS
SELECT
    r.studentNum                                  AS 교육생번호,
    sac.userName                                  AS 교육생명,
    sac.residentNum                               AS 주민번호뒷자리,
    r.registerNum                                 AS 수강등록번호,
    c.curriculumName                              AS 개설과정명,
    TO_CHAR(oc.curriculumStartDate, 'YYYY-MM-DD') AS 과정시작일,
    TO_CHAR(oc.curriculumEndDate,   'YYYY-MM-DD') AS 과정종료일,
    cr.classroomName                              AS 강의실명,
    cs.completionName                             AS 수료구분,
    os.openSubjectNum                             AS 과목번호,
    s.subjectName                                 AS 과목명,
    TO_CHAR(os.subjectStartDate, 'YYYY-MM-DD')    AS 과목시작일,
    TO_CHAR(os.subjectEndDate,   'YYYY-MM-DD')    AS 과목종료일,
    b.bookName                                    AS 교재명,
    tac.userName                                  AS 교사명,
    os.attendancePoint                            AS 출결배점,
    os.writtenPoint                               AS 필기배점,
    os.practicalPoint                             AS 실기배점,
    sc.attendanceScore                            AS 출결점수,
    sc.writtenScore                               AS 필기점수,
    sc.practicalScore                             AS 실기점수,
    (SELECT TO_CHAR(MAX(e.examDate), 'YYYY-MM-DD') FROM exam e
      WHERE e.openSubjectNum = os.openSubjectNum
        AND e.examTypeCode = 'W')                 AS 필기시험일,
    (SELECT MAX(e.questionFileName) FROM exam e
      WHERE e.openSubjectNum = os.openSubjectNum
        AND e.examTypeCode = 'W')                 AS 필기시험문제,
    (SELECT TO_CHAR(MAX(e.examDate), 'YYYY-MM-DD') FROM exam e
      WHERE e.openSubjectNum = os.openSubjectNum
        AND e.examTypeCode = 'P')                 AS 실기시험일,
    (SELECT MAX(e.questionFileName) FROM exam e
      WHERE e.openSubjectNum = os.openSubjectNum
        AND e.examTypeCode = 'P')                 AS 실기시험문제
FROM registerStudent r
     INNER JOIN account          sac ON sac.accountNum       = r.studentNum
     INNER JOIN openCurriculum   oc  ON oc.openCurriculumNum = r.openCurriculumNum
     INNER JOIN curriculum       c   ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN classroom        cr  ON cr.classroomNum      = oc.classroomNum
     INNER JOIN completionStatus cs  ON cs.completionCode    = r.completionCode
     INNER JOIN openSubject      os  ON os.openCurriculumNum = r.openCurriculumNum
     INNER JOIN subject          s   ON s.subjectNum         = os.subjectNum
     INNER JOIN account          tac ON tac.accountNum       = os.teacherNum
     LEFT OUTER JOIN openSubjectBook osb ON osb.openSubjectNum = os.openSubjectNum
     LEFT OUTER JOIN book            b   ON b.bookNum          = osb.bookNum
     LEFT OUTER JOIN studentScore    sc  ON sc.openSubjectNum  = os.openSubjectNum
                                        AND sc.registerNum     = r.registerNum;

------------------------------------------------------------------------------
-- 11. vwAttendanceSummary  -  교육생별 출결 집계
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwAttendanceSummary AS
SELECT
    수강등록번호,
    개설과정번호,
    교육생명,
    과정명,
    강의실,
    COUNT(*)                                                AS 전체일수,
    SUM(CASE WHEN 근태코드 = 'P' THEN 1 ELSE 0 END)          AS 정상,
    SUM(CASE WHEN 근태코드 = 'L' THEN 1 ELSE 0 END)          AS 지각,
    SUM(CASE WHEN 근태코드 = 'E' THEN 1 ELSE 0 END)          AS 조퇴,
    SUM(CASE WHEN 근태코드 = 'A' THEN 1 ELSE 0 END)          AS 결석,
    SUM(CASE WHEN 근태코드 = 'O' THEN 1 ELSE 0 END)          AS 외출,
    SUM(CASE WHEN 근태코드 = 'S' THEN 1 ELSE 0 END)          AS 병가,
    SUM(CASE WHEN 근태코드 = 'X' THEN 1 ELSE 0 END)          AS 기타,
    ROUND(SUM(CASE WHEN 근태코드 = 'A' THEN 0 ELSE 1 END) * 100 / COUNT(*), 1)
                                                            AS 출석률
FROM vwAttendance
GROUP BY 수강등록번호, 개설과정번호, 교육생명, 과정명, 강의실;

------------------------------------------------------------------------------
-- 12. vwAttendanceMonthly  -  월별 출결 집계
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwAttendanceMonthly AS
SELECT
    개설과정번호,
    과정명,
    연도,
    연월,
    COUNT(*)                                                AS 전체일수,
    COUNT(DISTINCT 수강등록번호)                             AS 교육생수,
    SUM(CASE WHEN 근태코드 = 'P' THEN 1 ELSE 0 END)          AS 정상,
    SUM(CASE WHEN 근태코드 = 'L' THEN 1 ELSE 0 END)          AS 지각,
    SUM(CASE WHEN 근태코드 = 'E' THEN 1 ELSE 0 END)          AS 조퇴,
    SUM(CASE WHEN 근태코드 = 'A' THEN 1 ELSE 0 END)          AS 결석,
    ROUND(SUM(CASE WHEN 근태코드 = 'A' THEN 0 ELSE 1 END) * 100 / COUNT(*), 1)
                                                            AS 출석률
FROM vwAttendance
GROUP BY 개설과정번호, 과정명, 연도, 연월;

------------------------------------------------------------------------------
-- 13. vwApplicant  -  지원자 면접·선발 현황
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwApplicant AS
SELECT
    a.applicantNum                                AS 지원번호,
    oc.openCurriculumNum                          AS 개설과정번호,
    c.curriculumName                              AS 지원과정명,
    a.applicantName                               AS 지원자명,
    a.aResidentNum                                AS 주민번호뒷자리,
    a.tel                                         AS 전화번호,
    TO_CHAR(a.applyDate,     'YYYY')              AS 지원연도,
    TO_CHAR(a.applyDate,     'YYYY-MM')           AS 지원연월,
    TO_CHAR(a.applyDate - MOD(TRUNC(a.applyDate) - DATE '2025-01-06', 7), 'YYYY-MM-DD') AS 지원주,
    TO_CHAR(a.applyDate,     'YYYY-MM-DD')        AS 지원일,
    TO_CHAR(a.interviewDate, 'YYYY-MM-DD')        AS 면접일,
    a.interviewScore                              AS 면접점수,
    iac.userName                                  AS 면접관명,
    CASE WHEN a.passYn IS NULL THEN '면접 전'
         WHEN a.passYn = 'Y'   THEN '합격'
         ELSE '불합격' END                         AS 합격여부,
    a.registerNum                                 AS 수강등록번호,
    NVL2(a.registerNum, '등록완료', '미등록')       AS 수강등록여부
FROM applicant a
     INNER JOIN openCurriculum oc  ON oc.openCurriculumNum = a.openCurriculumNum
     INNER JOIN curriculum     c   ON c.curriculumNum      = oc.curriculumNum
     LEFT OUTER JOIN account   iac ON iac.accountNum       = a.interviewerNum;

------------------------------------------------------------------------------
-- 14. vwCounselLog  -  상담일지
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwCounselLog AS
SELECT
    cl.counselNum                            AS 상담번호,
    cl.registerNum                           AS 수강등록번호,
    r.openCurriculumNum                      AS 개설과정번호,
    c.curriculumName                         AS 과정명,
    sac.userName                             AS 교육생명,
    TO_CHAR(cl.counselDate, 'YYYY-MM-DD')    AS 상담일,
    TO_CHAR(cl.counselDate, 'YYYY')          AS 상담연도,
    TO_CHAR(cl.counselDate, 'YYYY-MM')       AS 상담연월,
    TO_CHAR(cl.counselDate - MOD(TRUNC(cl.counselDate) - DATE '2025-01-06', 7), 'YYYY-MM-DD') AS 상담주,
    cl.counselContent                        AS 상담내용,
    cl.privateComment                        AS 비공개메모,
    cac.userName                             AS 상담자명,
    DECODE(cl.counselorRole, 'A', '관리자', 'T', '교사') AS 상담자구분
FROM counselLog cl
     INNER JOIN registerStudent r   ON r.registerNum        = cl.registerNum
     INNER JOIN account         sac ON sac.accountNum       = r.studentNum
     INNER JOIN openCurriculum  oc  ON oc.openCurriculumNum = r.openCurriculumNum
     INNER JOIN curriculum      c   ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN account         cac ON cac.accountNum       = cl.counselorNum;

------------------------------------------------------------------------------
-- 15. vwBookDistribution  -  교재 배부 현황
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwBookDistribution AS
SELECT
    bd.distributionNum                          AS 배부번호,
    bd.registerNum                              AS 수강등록번호,
    sac.userName                                AS 교육생명,
    c.curriculumName                            AS 과정명,
    bd.openSubjectNum                           AS 과목번호,
    s.subjectName                               AS 과목명,
    b.bookName                                  AS 교재명,
    b.publisherName                             AS 출판사명,
    TO_CHAR(bd.distributeDate, 'YYYY')          AS 배부연도,
    TO_CHAR(bd.distributeDate, 'YYYY-MM')       AS 배부연월,
    TO_CHAR(bd.distributeDate - MOD(TRUNC(bd.distributeDate) - DATE '2025-01-06', 7), 'YYYY-MM-DD') AS 배부주,
    TO_CHAR(bd.distributeDate, 'YYYY-MM-DD')    AS 배부일,
    DECODE(bd.receiveYn, 'Y', '수령', 'N', '미수령') AS 수령여부
FROM bookDistribution bd
     INNER JOIN registerStudent r   ON r.registerNum        = bd.registerNum
     INNER JOIN account         sac ON sac.accountNum       = r.studentNum
     INNER JOIN openCurriculum  oc  ON oc.openCurriculumNum = r.openCurriculumNum
     INNER JOIN curriculum      c   ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN openSubject     os  ON os.openSubjectNum    = bd.openSubjectNum
     INNER JOIN subject         s   ON s.subjectNum         = os.subjectNum
     INNER JOIN book            b   ON b.bookNum            = bd.bookNum;

------------------------------------------------------------------------------
-- 16. vwEmployment  -  취업·고용보험 현황
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwEmployment AS
SELECT
    e.registerNum                              AS 수강등록번호,
    sac.userName                               AS 교육생명,
    sac.tel                                    AS 전화번호,
    c.curriculumName                           AS 과정명,
    cs.completionName                          AS 수료구분,
    TO_CHAR(r.completionDate, 'YYYY-MM-DD')    AS 수료일,
    DECODE(e.employmentYn, 'Y', '취업', 'N', '미취업') AS 취업여부,
    TO_CHAR(e.employmentDate, 'YYYY')          AS 취업연도,
    TO_CHAR(e.employmentDate, 'YYYY-MM')       AS 취업연월,
    TO_CHAR(e.employmentDate - MOD(TRUNC(e.employmentDate) - DATE '2025-01-06', 7), 'YYYY-MM-DD') AS 취업주,
    TO_CHAR(e.employmentDate, 'YYYY-MM-DD')    AS 취업일,
    e.companyName                              AS 회사명,
    e.jobTitle                                 AS 직무,
    et.employmentTypeName                      AS 고용형태,
    DECODE(e.insuranceYn, 'Y', '가입', 'N', '미가입') AS 고용보험,
    TO_CHAR(e.insuranceDate, 'YYYY-MM-DD')     AS 보험가입일,
    (SELECT COUNT(*) FROM jobSeekActivity j
      WHERE j.registerNum = e.registerNum)     AS 취업활동건수,
    (SELECT COUNT(*) FROM reemploymentSupport sp
      WHERE sp.registerNum = e.registerNum)    AS 재취업지원건수
FROM employment e
     INNER JOIN registerStudent  r   ON r.registerNum        = e.registerNum
     INNER JOIN account          sac ON sac.accountNum       = r.studentNum
     INNER JOIN openCurriculum   oc  ON oc.openCurriculumNum = r.openCurriculumNum
     INNER JOIN curriculum       c   ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN completionStatus cs  ON cs.completionCode    = r.completionCode
     LEFT OUTER JOIN employmentType et ON et.employmentTypeCode = e.employmentTypeCode;

------------------------------------------------------------------------------
-- 17. vwJobSeekActivity  -  취업 활동 내역
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwJobSeekActivity AS
SELECT
    j.activityNum                            AS 활동번호,
    j.registerNum                            AS 수강등록번호,
    sac.userName                             AS 교육생명,
    c.curriculumName                         AS 과정명,
    cs.completionName                        AS 수료구분,
    TO_CHAR(j.activityDate, 'YYYY-MM-DD')    AS 활동일,
    TO_CHAR(j.activityDate, 'YYYY')          AS 활동연도,
    TO_CHAR(j.activityDate, 'YYYY-MM')       AS 활동연월,
    TO_CHAR(j.activityDate - MOD(TRUNC(j.activityDate) - DATE '2025-01-06', 7), 'YYYY-MM-DD') AS 활동주,
    j.activityContent                        AS 활동내용,
    j.applyCompany                           AS 지원회사
FROM jobSeekActivity j
     INNER JOIN registerStudent  r   ON r.registerNum        = j.registerNum
     INNER JOIN account          sac ON sac.accountNum       = r.studentNum
     INNER JOIN openCurriculum   oc  ON oc.openCurriculumNum = r.openCurriculumNum
     INNER JOIN curriculum       c   ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN completionStatus cs  ON cs.completionCode    = r.completionCode;

------------------------------------------------------------------------------
-- 18. vwTeacherEvaluation  -  교사 평가 결과
--
--   교육생이 몇 점을 줬는지 교사가 알 수 없도록 교사·과목 단위로 집계한다.
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwTeacherEvaluation AS
SELECT
    os.teacherNum                        AS 교사번호,
    tac.userName                         AS 교사명,
    os.openSubjectNum                    AS 과목번호,
    s.subjectName                        AS 과목명,
    c.curriculumName                     AS 과정명,
    ei.itemNum                           AS 평가항목번호,
    ei.itemName                          AS 평가항목,
    COUNT(*)                             AS 응답수,
    ROUND(AVG(td.score), 1)              AS 평균점수,
    MIN(td.score)                        AS 최저점,
    MAX(td.score)                        AS 최고점
FROM teacherEvaluation te
     INNER JOIN teacherEvaluationDetail td ON td.evaluationNum   = te.evaluationNum
     INNER JOIN evaluationItem          ei ON ei.itemNum         = td.itemNum
     INNER JOIN openSubject             os ON os.openSubjectNum  = te.openSubjectNum
     INNER JOIN subject                 s  ON s.subjectNum       = os.subjectNum
     INNER JOIN account                 tac ON tac.accountNum    = os.teacherNum
     INNER JOIN openCurriculum          oc ON oc.openCurriculumNum = te.openCurriculumNum
     INNER JOIN curriculum              c  ON c.curriculumNum      = oc.curriculumNum
GROUP BY os.teacherNum, tac.userName, os.openSubjectNum, s.subjectName,
         c.curriculumName, ei.itemNum, ei.itemName;

------------------------------------------------------------------------------
-- 19. vwCompletionRate  -  과정별 수료율
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwCompletionRate AS
SELECT
    oc.openCurriculumNum                          AS 개설과정번호,
    c.curriculumName                              AS 과정명,
    TO_CHAR(oc.curriculumStartDate, 'YYYY-MM-DD') AS 과정시작일,
    TO_CHAR(oc.curriculumEndDate,   'YYYY-MM-DD') AS 과정종료일,
    cr.classroomName                              AS 강의실,
    cr.capacity                                   AS 정원,
    COUNT(*)                                      AS 등록인원,
    SUM(CASE WHEN r.completionCode = 'R' THEN 1 ELSE 0 END) AS 수강중,
    SUM(CASE WHEN r.completionCode = 'C' THEN 1 ELSE 0 END) AS 수료,
    SUM(CASE WHEN r.completionCode = 'D' THEN 1 ELSE 0 END) AS 중도탈락,
    ROUND(SUM(CASE WHEN r.completionCode = 'C' THEN 1 ELSE 0 END) * 100
          / COUNT(*), 1)                          AS 수료율,
    ROUND(SUM(CASE WHEN r.completionCode = 'D' THEN 1 ELSE 0 END) * 100
          / COUNT(*), 1)                          AS 중도탈락률,
    ROUND(COUNT(*) * 100 / cr.capacity, 1)        AS 정원충족률
FROM registerStudent r
     INNER JOIN openCurriculum oc ON oc.openCurriculumNum = r.openCurriculumNum
     INNER JOIN curriculum     c  ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN classroom      cr ON cr.classroomNum      = oc.classroomNum
GROUP BY oc.openCurriculumNum, c.curriculumName, oc.curriculumStartDate,
         oc.curriculumEndDate, cr.classroomName, cr.capacity;

------------------------------------------------------------------------------
-- 20. vwEmploymentRate  -  과정별 취업률
--   취업률의 분모는 수료생 전원이다. 중도탈락자는 제외한다.
--   취업 정보를 아직 입력하지 않은 수료생이 분모에서 빠지면 취업률이 실제보다 높게 나온다.
--   미입력자는 미취업으로 센다.
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwEmploymentRate AS
SELECT
    oc.openCurriculumNum                          AS 개설과정번호,
    c.curriculumName                              AS 과정명,
    TO_CHAR(oc.curriculumEndDate, 'YYYY-MM-DD')   AS 과정종료일,
    COUNT(*)                                      AS 수료생수,
    SUM(CASE WHEN e.employmentYn = 'Y' THEN 1 ELSE 0 END) AS 취업자수,
    SUM(CASE WHEN e.insuranceYn  = 'Y' THEN 1 ELSE 0 END) AS 고용보험가입자수,
    SUM(CASE WHEN e.registerNum IS NULL THEN 1 ELSE 0 END) AS 취업정보미입력,
    ROUND(SUM(CASE WHEN e.employmentYn = 'Y' THEN 1 ELSE 0 END) * 100
          / COUNT(*), 1)                          AS 취업률,
    ROUND(SUM(CASE WHEN e.insuranceYn = 'Y' THEN 1 ELSE 0 END) * 100
          / COUNT(*), 1)                          AS 고용보험가입률
FROM registerStudent r
     INNER JOIN openCurriculum  oc ON oc.openCurriculumNum = r.openCurriculumNum
     INNER JOIN curriculum      c  ON c.curriculumNum      = oc.curriculumNum
     LEFT OUTER JOIN employment e  ON e.registerNum        = r.registerNum
WHERE r.completionCode = 'C'
GROUP BY oc.openCurriculumNum, c.curriculumName, oc.curriculumEndDate;

------------------------------------------------------------------------------
-- 21. vwFinalScore  -  최종 성적 + 과목 내 석차
------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vwFinalScore AS
SELECT
    sc.openSubjectNum                          AS 과목번호,
    s.subjectName                              AS 과목명,
    c.curriculumName                           AS 과정명,
    sc.registerNum                             AS 수강등록번호,
    sac.userName                               AS 교육생명,
    tac.userName                               AS 교사명,
    sc.attendanceScore                         AS 출결점수,
    sc.writtenScore                            AS 필기점수,
    sc.practicalScore                          AS 실기점수,
    sc.attendanceScore + sc.writtenScore + sc.practicalScore AS 총점,
    -- 세 점수 중 하나라도 미등록이면 총점이 null 이 된다.
    -- 이때 등급을 F 로 매기면 "0점" 과 "아직 안 넣음" 이 구분되지 않으므로 null 로 둔다.
    CASE WHEN sc.attendanceScore IS NULL
           OR sc.writtenScore    IS NULL
           OR sc.practicalScore  IS NULL                                     THEN NULL
         WHEN sc.attendanceScore + sc.writtenScore + sc.practicalScore >= 90 THEN 'A'
         WHEN sc.attendanceScore + sc.writtenScore + sc.practicalScore >= 80 THEN 'B'
         WHEN sc.attendanceScore + sc.writtenScore + sc.practicalScore >= 70 THEN 'C'
         WHEN sc.attendanceScore + sc.writtenScore + sc.practicalScore >= 60 THEN 'D'
         ELSE 'F' END                          AS 등급,
    -- NULLS LAST 를 빼면 총점이 null 인 행이 1등으로 올라온다
    RANK() OVER (PARTITION BY sc.openSubjectNum
                 ORDER BY sc.attendanceScore + sc.writtenScore
                          + sc.practicalScore DESC NULLS LAST) AS 과목내석차
FROM studentScore sc
     INNER JOIN openSubject     os  ON os.openSubjectNum    = sc.openSubjectNum
     INNER JOIN subject         s   ON s.subjectNum         = os.subjectNum
     INNER JOIN openCurriculum  oc  ON oc.openCurriculumNum = sc.openCurriculumNum
     INNER JOIN curriculum      c   ON c.curriculumNum      = oc.curriculumNum
     INNER JOIN registerStudent r   ON r.registerNum        = sc.registerNum
     INNER JOIN account         sac ON sac.accountNum       = r.studentNum
     INNER JOIN account         tac ON tac.accountNum       = os.teacherNum;

COMMIT;
