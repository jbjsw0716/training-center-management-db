-- 개설 과정, 수강 이력, 출결과 수료를 확인합니다.
SELECT 개설과정명, 강의실명, 정원, 교육생등록인원 FROM vwOpenCurriculumStatus;
SELECT 과정명, 교육생명, 수료구분 FROM vwStudentCourse;
SELECT 과정명, 전체일수, 정상, 출석률 FROM vwAttendanceSummary;
SELECT 과정명, 등록인원, 수료, 수료율 FROM vwCompletionRate;

-- 다른 기본키로도 동일한 과정·강의실·시작일을 등록할 수 없어야 합니다.
SET SERVEROUTPUT ON
DECLARE
    duplicate_accepted EXCEPTION;
BEGIN
    SAVEPOINT duplicate_schedule_test;
    INSERT INTO openCurriculum (
        openCurriculumNum, curriculumNum, classroomNum, curriculumStartDate, curriculumEndDate
    )
    SELECT 900002, curriculumNum, classroomNum, curriculumStartDate, curriculumEndDate
      FROM openCurriculum
     WHERE openCurriculumNum = 900001;

    ROLLBACK TO duplicate_schedule_test;
    RAISE duplicate_accepted;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO duplicate_schedule_test;
        DBMS_OUTPUT.PUT_LINE('PASS: duplicate schedule rejected');
    WHEN duplicate_accepted THEN
        RAISE_APPLICATION_ERROR(-20001, 'Expected a duplicate schedule rejection');
END;
/
