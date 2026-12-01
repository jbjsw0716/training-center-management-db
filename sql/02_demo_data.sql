-- 가상 데이터입니다. 계정 필드는 스키마의 필수값만 채웁니다.
INSERT INTO userRole (roleCode, roleName) VALUES ('S', '교육생');
INSERT INTO completionStatus (completionCode, completionName) VALUES ('R', '수강중');
INSERT INTO completionStatus (completionCode, completionName) VALUES ('C', '수료');
INSERT INTO completionStatus (completionCode, completionName) VALUES ('D', '중도탈락');
INSERT INTO attendanceStatus (statusCode, statusName, autoJudgeYn) VALUES ('P', '정상', 'Y');
INSERT INTO attendanceStatus (statusCode, statusName, autoJudgeYn) VALUES ('L', '지각', 'Y');
INSERT INTO attendanceStatus (statusCode, statusName, autoJudgeYn) VALUES ('E', '조퇴', 'Y');
INSERT INTO attendanceStatus (statusCode, statusName, autoJudgeYn) VALUES ('A', '결석', 'Y');

INSERT INTO account (accountNum, loginId, roleCode, userName, residentNum, tel, passwordHash, passwordSalt)
VALUES (900001, 'demo-student', 'S', '예시 교육생', '0000000', 'DEMO-001',
        RPAD('0', 64, '0'), 'demo-placeholder');
INSERT INTO student (studentNum, dateOfRegistration) VALUES (900001, DATE '2026-03-02');

INSERT INTO classroom (classroomNum, classroomName, capacity) VALUES (900001, '예시 강의실', 12);
INSERT INTO curriculum (curriculumNum, curriculumName, curriculumGoal, standardMonths)
VALUES (900001, '예시 Java 개발 과정', '웹 애플리케이션 개발 실습', 6);
INSERT INTO openCurriculum (openCurriculumNum, curriculumNum, classroomNum, curriculumStartDate, curriculumEndDate)
VALUES (900001, 900001, 900001, DATE '2026-03-02', DATE '2026-08-28');

INSERT INTO registerStudent (registerNum, openCurriculumNum, studentNum, registerDate, completionCode, completionDate)
VALUES (900001, 900001, 900001, DATE '2026-03-02', 'C', DATE '2026-08-28');

INSERT INTO attendance (registerNum, attendDate, checkInTime, checkOutTime)
VALUES (900001, DATE '2026-03-02', DATE '2026-03-02' + 9 / 24, DATE '2026-03-02' + 18 / 24);
COMMIT;
