------------------------------------------------------------------------------
-- DDL.sql  -  교육센터 운영 관리 시스템 테이블 정의
--
-- 재실행이 가능하도록 DROP 부터 시작한다. (A-6)
--
-- 네이밍 (A-5) : 캐멀 표기, 언더바를 단어 구분자로 쓰지 않는다.
--   테이블은 접두어 없음 / 시퀀스 seq / 인덱스 idx / 뷰 vw
--   기본키 pk / 외래키 fk / 유일키 uq / 체크 ck
------------------------------------------------------------------------------

SET DEFINE OFF

------------------------------------------------------------------------------
-- 1. 기존 객체 삭제 (생성의 역순 — 자식부터 지운다)
------------------------------------------------------------------------------
-- 테이블 33개
DROP TABLE teacherEvaluationDetail;
DROP TABLE teacherEvaluation;
DROP TABLE evaluationItem;
DROP TABLE reemploymentSupport;
DROP TABLE jobSeekActivity;
DROP TABLE employment;
DROP TABLE employmentType;
DROP TABLE bookDistribution;
DROP TABLE counselLog;
DROP TABLE attendanceModifyHistory;
DROP TABLE attendance;
DROP TABLE attendanceStatus;
DROP TABLE studentScore;
DROP TABLE exam;
DROP TABLE examType;
DROP TABLE applicant;
DROP TABLE registerStudent;
DROP TABLE completionStatus;
DROP TABLE openSubjectBook;
DROP TABLE openSubject;
DROP TABLE openCurriculum;
DROP TABLE holiday;
DROP TABLE subjectOfCurriculum;
DROP TABLE teachableSubject;
DROP TABLE book;
DROP TABLE classroom;
DROP TABLE subject;
DROP TABLE curriculum;
DROP TABLE student;
DROP TABLE teacher;
DROP TABLE admin;
DROP TABLE account;
DROP TABLE userRole;

-- 시퀀스 18개
DROP SEQUENCE seqAccount;
DROP SEQUENCE seqCurriculum;
DROP SEQUENCE seqSubject;
DROP SEQUENCE seqClassroom;
DROP SEQUENCE seqBook;
DROP SEQUENCE seqHoliday;
DROP SEQUENCE seqOpenCurriculum;
DROP SEQUENCE seqOpenSubject;
DROP SEQUENCE seqRegisterStudent;
DROP SEQUENCE seqApplicant;
DROP SEQUENCE seqExam;
DROP SEQUENCE seqAttendanceModifyHistory;
DROP SEQUENCE seqCounselLog;
DROP SEQUENCE seqBookDistribution;
DROP SEQUENCE seqJobSeekActivity;
DROP SEQUENCE seqReemploymentSupport;
DROP SEQUENCE seqEvaluationItem;
DROP SEQUENCE seqTeacherEvaluation;
------------------------------------------------------------------------------
-- 2. 테이블 생성 (부모 테이블이 먼저 온다)
------------------------------------------------------------------------------

-- ============================== 계정 ==============================

-- 사용자역할 : 관리자·교사·교육생 역할 구분 코드
--   근거 요구사항 : A-2
-- A: 관리자 / T: 교사 / S: 교육생
CREATE TABLE userRole (
    roleCode CHAR(1)       NOT NULL,
    roleName VARCHAR2(20)  NOT NULL,
    CONSTRAINT pkUserRole PRIMARY KEY (roleCode),
    CONSTRAINT uqUserRoleName UNIQUE (roleName),
    CONSTRAINT ckUserRoleCode CHECK (roleCode IN ('A', 'T', 'S'))
);

-- 계정 : 로그인 정보와 공통 인적사항을 관리
--   근거 요구사항 : A-2, B-1, C-1, D-1
CREATE TABLE account (
    accountNum          NUMBER        NOT NULL,
    loginId             VARCHAR2(20)  NOT NULL,
    roleCode            CHAR(1)       NOT NULL,
    userName            VARCHAR2(30)  NOT NULL,
    residentNum         CHAR(7)       NOT NULL,
    tel                 VARCHAR2(20)  NOT NULL,
    passwordHash        CHAR(64)      NOT NULL,
    passwordSalt        VARCHAR2(32)  NOT NULL,
    passwordChangedDate DATE,
    CONSTRAINT pkAccount PRIMARY KEY (accountNum),
    CONSTRAINT uqAccountRole UNIQUE (accountNum, roleCode),
    CONSTRAINT uqAccountLoginId UNIQUE (loginId),
    CONSTRAINT uqAccountTel UNIQUE (tel),
    CONSTRAINT fkAccountUserRole1 FOREIGN KEY (roleCode) REFERENCES userRole (roleCode)
);

-- 관리자 : 관리자 계정 목록
--   근거 요구사항 : A-2, B-1
CREATE TABLE admin (
    adminNum NUMBER                         NOT NULL,
    roleCode CHAR(1)        DEFAULT 'A'     NOT NULL,
    CONSTRAINT pkAdmin PRIMARY KEY (adminNum),
    CONSTRAINT fkAdminAccount1 FOREIGN KEY (adminNum, roleCode) REFERENCES account (accountNum, roleCode),
    CONSTRAINT ckAdminRole CHECK (roleCode = 'A')
);

-- 교사 : 교사 계정 목록
--   근거 요구사항 : A-2, B-3, C-1
CREATE TABLE teacher (
    teacherNum NUMBER                         NOT NULL,
    roleCode   CHAR(1)        DEFAULT 'T'     NOT NULL,
    CONSTRAINT pkTeacher PRIMARY KEY (teacherNum),
    CONSTRAINT fkTeacherAccount1 FOREIGN KEY (teacherNum, roleCode) REFERENCES account (accountNum, roleCode),
    CONSTRAINT ckTeacherRole CHECK (roleCode = 'T')
);

-- 교육생 : 교육생 계정 목록
--   근거 요구사항 : A-2, B-6, D-1
CREATE TABLE student (
    studentNum         NUMBER                         NOT NULL,
    roleCode           CHAR(1)        DEFAULT 'S'     NOT NULL,
    dateOfRegistration DATE           DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pkStudent PRIMARY KEY (studentNum),
    CONSTRAINT fkStudentAccount1 FOREIGN KEY (studentNum, roleCode) REFERENCES account (accountNum, roleCode),
    CONSTRAINT ckStudentRole CHECK (roleCode = 'S')
);

-- ============================== 기초 ==============================

-- 교육 과정 : 교육 과정 기본정보
--   근거 요구사항 : A-3, B-2, B-4
CREATE TABLE curriculum (
    curriculumNum  NUMBER        NOT NULL,
    curriculumName VARCHAR2(60)  NOT NULL,
    curriculumGoal VARCHAR2(300),
    standardMonths NUMBER(2)     NOT NULL,
    CONSTRAINT pkCurriculum PRIMARY KEY (curriculumNum),
    CONSTRAINT uqCurriculumName UNIQUE (curriculumName),
    CONSTRAINT ckCurriculumMonths CHECK (standardMonths IN (6, 7))
);

-- 교육 과목 : 교육 과목 기본정보
--   근거 요구사항 : A-3, B-2
CREATE TABLE subject (
    subjectNum  NUMBER        NOT NULL,
    subjectName VARCHAR2(60)  NOT NULL,
    CONSTRAINT pkSubject PRIMARY KEY (subjectNum),
    CONSTRAINT uqSubjectName UNIQUE (subjectName)
);

-- 강의실 : 강의실명과 수용 정원
--   근거 요구사항 : A-3, B-2, B-4
CREATE TABLE classroom (
    classroomNum  NUMBER        NOT NULL,
    classroomName VARCHAR2(30)  NOT NULL,
    capacity      NUMBER(2)     NOT NULL,
    CONSTRAINT pkClassroom PRIMARY KEY (classroomNum),
    CONSTRAINT uqClassroomName UNIQUE (classroomName),
    CONSTRAINT ckClassroomCapacity CHECK (capacity BETWEEN 1 AND 30)
);

-- 교재 : 교재명과 출판사 정보
--   근거 요구사항 : B-2, B-5, B-11
CREATE TABLE book (
    bookNum       NUMBER        NOT NULL,
    bookName      VARCHAR2(80)  NOT NULL,
    publisherName VARCHAR2(40),
    CONSTRAINT pkBook PRIMARY KEY (bookNum),
    CONSTRAINT uqBookTitle UNIQUE (bookName, publisherName)
);

-- 강의가능과목 : 교사와 강의 가능 과목의 N:M 해소
--   근거 요구사항 : B-3, B-5
CREATE TABLE teachableSubject (
    teacherNum NUMBER        NOT NULL,
    subjectNum NUMBER        NOT NULL,
    CONSTRAINT pkTeachableSubject PRIMARY KEY (teacherNum, subjectNum),
    CONSTRAINT fkTeachableSubjectTeacher1 FOREIGN KEY (teacherNum) REFERENCES teacher (teacherNum),
    CONSTRAINT fkTeachableSubjectSubject2 FOREIGN KEY (subjectNum) REFERENCES subject (subjectNum)
);

-- 과정별과목구성 : 과정과 과목의 N:M 해소
--   근거 요구사항 : A-3, B-2
CREATE TABLE subjectOfCurriculum (
    curriculumNum NUMBER        NOT NULL,
    subjectNum    NUMBER        NOT NULL,
    CONSTRAINT pkSubjectOfCurriculum PRIMARY KEY (curriculumNum, subjectNum),
    CONSTRAINT fkSubjectOfCurriculumCurriculum1 FOREIGN KEY (curriculumNum) REFERENCES curriculum (curriculumNum),
    CONSTRAINT fkSubjectOfCurriculumSubject2 FOREIGN KEY (subjectNum) REFERENCES subject (subjectNum)
);

-- 휴일 : 출결 자동판정 제외 휴일
--   근거 요구사항 : D-3
CREATE TABLE holiday (
    holidayNum  NUMBER        NOT NULL,
    holidayDate DATE          NOT NULL,
    holidayName VARCHAR2(30)  NOT NULL,
    CONSTRAINT pkHoliday PRIMARY KEY (holidayNum),
    CONSTRAINT uqHolidayDate UNIQUE (holidayDate),
    CONSTRAINT ckHolidayDate CHECK (holidayDate = TRUNC(holidayDate))
);

-- ============================== 개설 ==============================

-- 개설과정 : 시행 확정된 과정 회차와 강의실
--   근거 요구사항 : A-4, B-4
CREATE TABLE openCurriculum (
    openCurriculumNum   NUMBER        NOT NULL,
    curriculumNum       NUMBER        NOT NULL,
    classroomNum        NUMBER        NOT NULL,
    curriculumStartDate DATE          NOT NULL,
    curriculumEndDate   DATE          NOT NULL,
    CONSTRAINT pkOpenCurriculum PRIMARY KEY (openCurriculumNum),
    CONSTRAINT uqOpenCurriculumRef UNIQUE (openCurriculumNum, curriculumNum),
    CONSTRAINT uqOpenCurriculumSchedule UNIQUE (curriculumNum, classroomNum, curriculumStartDate),
    CONSTRAINT fkOpenCurriculumCurriculum1 FOREIGN KEY (curriculumNum) REFERENCES curriculum (curriculumNum),
    CONSTRAINT fkOpenCurriculumClassroom2 FOREIGN KEY (classroomNum) REFERENCES classroom (classroomNum),
    CONSTRAINT ckOpenCurriculumPeriod CHECK (curriculumStartDate <= curriculumEndDate)
);

-- 개설과목 : 개설과정에 종속된 실제 진행 과목
--   근거 요구사항 : B-4, B-5, C-2, C-3
CREATE TABLE openSubject (
    openSubjectNum    NUMBER        NOT NULL,
    openCurriculumNum NUMBER        NOT NULL,
    curriculumNum     NUMBER        NOT NULL,
    teacherNum        NUMBER        NOT NULL,
    subjectNum        NUMBER        NOT NULL,
    subjectStartDate  DATE          NOT NULL,
    subjectEndDate    DATE          NOT NULL,
    attendancePoint   NUMBER(3),
    writtenPoint      NUMBER(3),
    practicalPoint    NUMBER(3),
    CONSTRAINT pkOpenSubject PRIMARY KEY (openSubjectNum),
    CONSTRAINT uqOpenSubjectCurriculum UNIQUE (openSubjectNum, openCurriculumNum),
    CONSTRAINT uqOpenSubjectSubject UNIQUE (openCurriculumNum, subjectNum),
    CONSTRAINT fkOpenSubjectOpenCurriculum1 FOREIGN KEY (openCurriculumNum, curriculumNum) REFERENCES openCurriculum (openCurriculumNum, curriculumNum),
    CONSTRAINT fkOpenSubjectSubjectOfCurriculum2 FOREIGN KEY (curriculumNum, subjectNum) REFERENCES subjectOfCurriculum (curriculumNum, subjectNum),
    CONSTRAINT fkOpenSubjectTeachableSubject3 FOREIGN KEY (teacherNum, subjectNum) REFERENCES teachableSubject (teacherNum, subjectNum),
    CONSTRAINT ckOpenSubjectPeriod CHECK (subjectStartDate <= subjectEndDate),
    CONSTRAINT ckOpenSubjectPoints CHECK ((attendancePoint IS NULL AND writtenPoint IS NULL AND practicalPoint IS NULL)
    	OR (attendancePoint IS NOT NULL AND writtenPoint IS NOT NULL AND practicalPoint IS NOT NULL
        	AND attendancePoint BETWEEN 20 AND 100
        	AND writtenPoint BETWEEN 0 AND 100
        	AND practicalPoint BETWEEN 0 AND 100
        	AND attendancePoint + writtenPoint + practicalPoint = 100))
);

-- 개설과목교재 : 개설과목과 교재의 N:M 해소
--   근거 요구사항 : B-5, B-11
CREATE TABLE openSubjectBook (
    openSubjectNum NUMBER        NOT NULL,
    bookNum        NUMBER        NOT NULL,
    CONSTRAINT pkOpenSubjectBook PRIMARY KEY (openSubjectNum, bookNum),
    CONSTRAINT fkOpenSubjectBookOpenSubject1 FOREIGN KEY (openSubjectNum) REFERENCES openSubject (openSubjectNum),
    CONSTRAINT fkOpenSubjectBookBook2 FOREIGN KEY (bookNum) REFERENCES book (bookNum)
);


-- ============================== 수강 ==============================

-- 수료구분코드 : 수강중(R)·수료(C)·중도탈락(D) 상태 코드
--   근거 요구사항 : B-4, B-6
CREATE TABLE completionStatus (
    completionCode CHAR(1)       NOT NULL,
    completionName VARCHAR2(20)  NOT NULL,
    CONSTRAINT pkCompletionStatus PRIMARY KEY (completionCode),
    CONSTRAINT uqCompletionName UNIQUE (completionName),
    CONSTRAINT ckCompletionStatusCode CHECK (completionCode IN ('R', 'C', 'D'))
);

-- 수강등록 : 교육생의 개설과정별 수강등록 이력
--   근거 요구사항 : B-4, B-6, D-1
CREATE TABLE registerStudent (
    registerNum       NUMBER                         NOT NULL,
    openCurriculumNum NUMBER                         NOT NULL,
    studentNum        NUMBER                         NOT NULL,
    registerDate      DATE           DEFAULT SYSDATE NOT NULL,
    completionCode    CHAR(1)        DEFAULT 'R'     NOT NULL,
    completionDate    DATE,
    CONSTRAINT pkRegisterStudent PRIMARY KEY (registerNum),
    CONSTRAINT uqRegisterStudentCourse UNIQUE (registerNum, openCurriculumNum),
    CONSTRAINT uqRegisterStudentPerson UNIQUE (openCurriculumNum, studentNum),
    CONSTRAINT fkRegisterStudentOpenCurriculum1 FOREIGN KEY (openCurriculumNum) REFERENCES openCurriculum (openCurriculumNum),
    CONSTRAINT fkRegisterStudentStudent2 FOREIGN KEY (studentNum) REFERENCES student (studentNum),
    CONSTRAINT fkRegisterStudentCompletionStatus3 FOREIGN KEY (completionCode) REFERENCES completionStatus (completionCode),
    CONSTRAINT ckRegisterStudentCompdate CHECK ((completionCode = 'R' AND completionDate IS NULL)
    	OR (completionCode <> 'R' AND completionDate IS NOT NULL)),
    CONSTRAINT ckRegisterStudentCompletionDate CHECK (completionDate IS NULL OR completionDate >= registerDate)
);

-- 지원자 : 개설과정별 지원자와 면접·선발 결과
--   근거 요구사항 : B-9
CREATE TABLE applicant (
    applicantNum      NUMBER                         NOT NULL,
    openCurriculumNum NUMBER                         NOT NULL,
    applicantName     VARCHAR2(30)                   NOT NULL,
    aResidentNum      CHAR(7)                        NOT NULL,
    tel               VARCHAR2(20)                   NOT NULL,
    applyDate         DATE           DEFAULT SYSDATE NOT NULL,
    interviewDate     DATE,
    interviewScore    NUMBER(3),
    interviewerNum    NUMBER,
    passYn            CHAR(1),
    registerNum       NUMBER,
    CONSTRAINT pkApplicant PRIMARY KEY (applicantNum),
    CONSTRAINT uqApplicantPerson UNIQUE (openCurriculumNum, aResidentNum, applicantName),
    CONSTRAINT uqApplicantRegister UNIQUE (registerNum),
    CONSTRAINT fkApplicantOpenCurriculum1 FOREIGN KEY (openCurriculumNum) REFERENCES openCurriculum (openCurriculumNum),
    CONSTRAINT fkApplicantAdmin2 FOREIGN KEY (interviewerNum) REFERENCES admin (adminNum),
    CONSTRAINT fkApplicantRegisterStudent3 FOREIGN KEY (registerNum, openCurriculumNum) REFERENCES registerStudent (registerNum, openCurriculumNum),
    CONSTRAINT ckApplicantScore CHECK (interviewScore IS NULL OR interviewScore BETWEEN 0 AND 100),
    CONSTRAINT ckApplicantPass CHECK (passYn IS NULL OR passYn IN ('Y', 'N')),
    CONSTRAINT ckApplicantTransfer CHECK (registerNum IS NULL OR passYn = 'Y'),
    CONSTRAINT ckApplicantInterview CHECK (passYn IS NULL 
    	OR (interviewDate IS NOT NULL AND interviewScore IS NOT NULL AND interviewerNum IS NOT NULL)),
    CONSTRAINT ckApplicantIntdate CHECK (interviewDate IS NULL OR interviewDate >= applyDate)
);

-- ============================== 성적 ==============================

-- 시험구분코드 : 필기(W) · 실기(P) 시험 구분 코드
--   근거 요구사항 : C-3, C-4
CREATE TABLE examType (
    examTypeCode CHAR(1)       NOT NULL,
    examTypeName VARCHAR2(20)  NOT NULL,
    CONSTRAINT pkExamType PRIMARY KEY (examTypeCode),
    CONSTRAINT uqExamTypeName UNIQUE (examTypeName),
    CONSTRAINT ckExamTypeCode CHECK (examTypeCode IN ('W', 'P'))
);

-- 시험 : 개설과목 시험과 문제 파일 정보
--   근거 요구사항 : B-7, C-3, D-2
CREATE TABLE exam (
    examNum          NUMBER        NOT NULL,
    openSubjectNum   NUMBER        NOT NULL,
    examTypeCode     CHAR(1)       NOT NULL,
    examDate         DATE,
    questionFileName VARCHAR2(100),
    fileRegisterDate DATE,
    CONSTRAINT pkExam PRIMARY KEY (examNum),
    CONSTRAINT uqExamSubjectType UNIQUE (openSubjectNum, examTypeCode),
    CONSTRAINT fkExamOpenSubject1 FOREIGN KEY (openSubjectNum) REFERENCES openSubject (openSubjectNum),
    CONSTRAINT fkExamExamType2 FOREIGN KEY (examTypeCode) REFERENCES examType (examTypeCode),
    CONSTRAINT ckExamFile CHECK ((questionFileName IS NULL AND fileRegisterDate IS NULL) 
    	OR (questionFileName IS NOT NULL AND fileRegisterDate IS NOT NULL))
);

-- 성적 : 수강등록 교육생의 개설과목별 성적
--   근거 요구사항 : B-7, C-4, D-2
CREATE TABLE studentScore (
    registerNum       NUMBER        NOT NULL,
    openSubjectNum    NUMBER        NOT NULL,
    openCurriculumNum NUMBER        NOT NULL,
    attendanceScore   NUMBER(3),
    writtenScore      NUMBER(3),
    practicalScore    NUMBER(3),
    CONSTRAINT pkStudentScore PRIMARY KEY (registerNum, openSubjectNum),
    CONSTRAINT fkStudentScoreRegisterStudent1 FOREIGN KEY (registerNum, openCurriculumNum) REFERENCES registerStudent (registerNum, openCurriculumNum),
    CONSTRAINT fkStudentScoreOpenSubject2 FOREIGN KEY (openSubjectNum, openCurriculumNum) REFERENCES openSubject (openSubjectNum, openCurriculumNum),
    CONSTRAINT ckStudentScoreRange CHECK ((attendanceScore IS NULL OR attendanceScore BETWEEN 0 AND 100) 
		AND (writtenScore IS NULL OR writtenScore BETWEEN 0 AND 100) 
		AND (practicalScore IS NULL OR practicalScore BETWEEN 0 AND 100))
);

-- ============================== 출결 ==============================

-- 근태상황코드 : 정상(P) · 지각(L) · 조퇴(E) · 외출(A) · 병가(S) · 결석(O) · 기타(X) 근태 상황 코드
--   근거 요구사항 : B-8, C-5, D-3
CREATE TABLE attendanceStatus (
    statusCode  CHAR(1)       NOT NULL,
    statusName  VARCHAR2(20)  NOT NULL,
    autoJudgeYn CHAR(1)       NOT NULL,
    CONSTRAINT pkAttendanceStatus PRIMARY KEY (statusCode),
    CONSTRAINT uqAttendanceStatusName UNIQUE (statusName),
    CONSTRAINT ckAttendanceStatusCode CHECK (statusCode IN ('P', 'L', 'E', 'A', 'O', 'S', 'X')),
    CONSTRAINT ckAttendanceStatusAutojudge CHECK (autoJudgeYn IN ('Y', 'N'))
);

-- 출결 : 수강등록별 일자 단위 출퇴근 기록
--   근거 요구사항 : B-8, C-5, D-3
CREATE TABLE attendance (
    registerNum      NUMBER        NOT NULL,
    attendDate       DATE          NOT NULL,
    checkInTime      DATE,
    checkOutTime     DATE,
    manualStatusCode CHAR(1),
    CONSTRAINT pkAttendance PRIMARY KEY (registerNum, attendDate),
    CONSTRAINT fkAttendanceRegisterStudent1 FOREIGN KEY (registerNum) REFERENCES registerStudent (registerNum),
    CONSTRAINT fkAttendanceAttendanceStatus2 FOREIGN KEY (manualStatusCode) REFERENCES attendanceStatus (statusCode),
    CONSTRAINT ckAttendanceTime CHECK (checkInTime IS NULL OR checkOutTime IS NULL OR checkInTime <= checkOutTime),
    CONSTRAINT ckAttendanceDate CHECK (attendDate = TRUNC(attendDate)),
    CONSTRAINT ckAttendanceIndate CHECK (checkInTime IS NULL OR TRUNC(checkInTime) = attendDate),
    CONSTRAINT ckAttendanceOutdate CHECK (checkOutTime IS NULL OR TRUNC(checkOutTime) = attendDate)
);

-- 출결수정이력 : 출결 상태 수정 이력
--   근거 요구사항 : B-8
CREATE TABLE attendanceModifyHistory (
    modifyNum        NUMBER                         NOT NULL,
    registerNum      NUMBER                         NOT NULL,
    attendDate       DATE                           NOT NULL,
    beforeStatusCode CHAR(1)                        NOT NULL,
    afterStatusCode  CHAR(1)                        NOT NULL,
    modifyReason     VARCHAR2(200)                  NOT NULL,
    modifyDateTime   DATE           DEFAULT SYSDATE NOT NULL,
    modifierNum      NUMBER                         NOT NULL,
    modifierRole     CHAR(1)                        NOT NULL,
    CONSTRAINT pkAttendanceModifyHistory PRIMARY KEY (modifyNum),
    CONSTRAINT fkAttendanceModifyHistoryAttendance1 FOREIGN KEY (registerNum, attendDate) REFERENCES attendance (registerNum, attendDate),
    CONSTRAINT fkAttendanceModifyHistoryAttendanceStatus2 FOREIGN KEY (beforeStatusCode) REFERENCES attendanceStatus (statusCode),
    CONSTRAINT fkAttendanceModifyHistoryAttendanceStatus3 FOREIGN KEY (afterStatusCode) REFERENCES attendanceStatus (statusCode),
    CONSTRAINT fkAttendanceModifyHistoryAccount4 FOREIGN KEY (modifierNum, modifierRole) REFERENCES account (accountNum, roleCode),
    CONSTRAINT ckAttendanceModifyHistoryRole CHECK (modifierRole IN ('A', 'T')),
    CONSTRAINT ckAttendanceModifyHistoryChanged CHECK (beforeStatusCode <> afterStatusCode),
    CONSTRAINT ckAttendanceModifyHistoryDate CHECK (modifyDateTime >= attendDate)
);

-- ============================== 부가 ==============================

-- 상담일지 : 교육생 상담 내용과 상담자 정보
--   근거 요구사항 : B-10, C-7, D-5
CREATE TABLE counselLog (
    counselNum     NUMBER        NOT NULL,
    registerNum    NUMBER        NOT NULL,
    counselDate    DATE          NOT NULL,
    counselContent VARCHAR2(500) NOT NULL,
    privateComment VARCHAR2(500),
    counselorNum   NUMBER        NOT NULL,
    counselorRole  CHAR(1)       NOT NULL,
    CONSTRAINT pkCounselLog PRIMARY KEY (counselNum),
    CONSTRAINT fkCounselLogRegisterStudent1 FOREIGN KEY (registerNum) REFERENCES registerStudent (registerNum),
    CONSTRAINT fkCounselLogAccount2 FOREIGN KEY (counselorNum, counselorRole) REFERENCES account (accountNum, roleCode),
    CONSTRAINT ckCounselLogRole CHECK (counselorRole IN ('A', 'T'))
);

-- 교재배부 : 교육생별 교재 배부 내역
--   근거 요구사항 : B-11
CREATE TABLE bookDistribution (
    distributionNum NUMBER                         NOT NULL,
    registerNum     NUMBER                         NOT NULL,
    openSubjectNum  NUMBER                         NOT NULL,
    bookNum         NUMBER                         NOT NULL,
    distributeDate  DATE           DEFAULT SYSDATE NOT NULL,
    receiveYn       CHAR(1)        DEFAULT 'N'     NOT NULL,
    CONSTRAINT pkBookDistribution PRIMARY KEY (distributionNum),
    CONSTRAINT uqBookDistribution UNIQUE (registerNum, openSubjectNum, bookNum),
    CONSTRAINT fkBookDistributionRegisterStudent1 FOREIGN KEY (registerNum) REFERENCES registerStudent (registerNum),
    CONSTRAINT fkBookDistributionOpenSubjectBook2 FOREIGN KEY (openSubjectNum, bookNum) REFERENCES openSubjectBook (openSubjectNum, bookNum),
    CONSTRAINT ckBookDistributionReceive CHECK (receiveYn IN ('Y', 'N'))
);

-- 고용형태코드 : 고용형태 코드 (정규(F)·계약직(C)·프리랜서(L)·기타(E))
--   근거 요구사항 : B-12
CREATE TABLE employmentType (
    employmentTypeCode CHAR(1)       NOT NULL,
    employmentTypeName VARCHAR2(20)  NOT NULL,
    CONSTRAINT pkEmploymentType PRIMARY KEY (employmentTypeCode),
    CONSTRAINT uqEmploymentTypeName UNIQUE (employmentTypeName),
    CONSTRAINT ckEmploymentTypeCode CHECK (employmentTypeCode IN ('F', 'C', 'L', 'E'))
);

-- 취업현황 : 수강등록별 취업·고용보험 현황
--   근거 요구사항 : B-12, C-8, D-6
CREATE TABLE employment (
    registerNum        NUMBER                         NOT NULL,
    employmentYn       CHAR(1)        DEFAULT 'N'     NOT NULL,
    employmentDate     DATE,
    companyName        VARCHAR2(50),
    jobTitle           VARCHAR2(40),
    employmentTypeCode CHAR(1),
    insuranceYn        CHAR(1)        DEFAULT 'N'     NOT NULL,
    insuranceDate      DATE,
    CONSTRAINT pkEmployment PRIMARY KEY (registerNum),
    CONSTRAINT fkEmploymentRegisterStudent1 FOREIGN KEY (registerNum) REFERENCES registerStudent (registerNum),
    CONSTRAINT fkEmploymentEmploymentType2 FOREIGN KEY (employmentTypeCode) REFERENCES employmentType (employmentTypeCode),
    CONSTRAINT ckEmploymentEmpyn CHECK (employmentYn IN ('Y', 'N')),
    CONSTRAINT ckEmploymentInsyn CHECK (insuranceYn IN ('Y', 'N')),
    CONSTRAINT ckEmploymentEmpinfo CHECK ((employmentYn = 'N' AND employmentDate IS NULL 
    		AND companyName IS NULL AND jobTitle IS NULL AND employmentTypeCode IS NULL) 
    	OR (employmentYn = 'Y' AND employmentDate IS NOT NULL 
    		AND companyName IS NOT NULL AND jobTitle IS NOT NULL AND employmentTypeCode IS NOT NULL)),
    CONSTRAINT ckEmploymentInsdate CHECK ((insuranceYn = 'N' AND insuranceDate IS NULL) OR (insuranceYn = 'Y' AND insuranceDate IS NOT NULL)),
    CONSTRAINT ckEmploymentInsvsemp CHECK (insuranceYn = 'N' OR employmentYn = 'Y')
);

-- 취업활동내역 : 교육생 구직 활동 기록
--   근거 요구사항 : D-6
CREATE TABLE jobSeekActivity (
    activityNum     NUMBER        NOT NULL,
    registerNum     NUMBER        NOT NULL,
    activityDate    DATE          NOT NULL,
    activityContent VARCHAR2(300) NOT NULL,
    applyCompany    VARCHAR2(50),
    CONSTRAINT pkJobSeekActivity PRIMARY KEY (activityNum),
    CONSTRAINT fkJobSeekActivityRegisterStudent1 FOREIGN KEY (registerNum) REFERENCES registerStudent (registerNum)
);

-- 재취업지원내역 : 관리자 재취업 지원 기록
--   근거 요구사항 : B-12
CREATE TABLE reemploymentSupport (
    supportNum     NUMBER        NOT NULL,
    registerNum    NUMBER        NOT NULL,
    supportDate    DATE          NOT NULL,
    supportContent VARCHAR2(300) NOT NULL,
    adminNum       NUMBER        NOT NULL,
    CONSTRAINT pkReemploymentSupport PRIMARY KEY (supportNum),
    CONSTRAINT fkReemploymentSupportRegisterStudent1 FOREIGN KEY (registerNum) REFERENCES registerStudent (registerNum),
    CONSTRAINT fkReemploymentSupportAdmin2 FOREIGN KEY (adminNum) REFERENCES admin (adminNum)
);

-- 교사평가항목 : 교사평가 문항과 사용 여부 (강의준비 · 전달력 · 질의응답 · 성실성 등)
--   근거 요구사항 : B-13
CREATE TABLE evaluationItem (
    itemNum  NUMBER                         NOT NULL,
    itemName VARCHAR2(60)                   NOT NULL,
    useYn    CHAR(1)        DEFAULT 'Y'     NOT NULL,
    CONSTRAINT pkEvaluationItem PRIMARY KEY (itemNum),
    CONSTRAINT uqEvaluationItemName UNIQUE (itemName),
    CONSTRAINT ckEvaluationItemUse CHECK (useYn IN ('Y', 'N'))
);

-- 교사평가 : 교육생의 개설과목 담당교사 평가
--   근거 요구사항 : B-13, C-6, D-4
CREATE TABLE teacherEvaluation (
    evaluationNum     NUMBER                         NOT NULL,
    registerNum       NUMBER                         NOT NULL,
    openSubjectNum    NUMBER                         NOT NULL,
    openCurriculumNum NUMBER                         NOT NULL,
    evaluationDate    DATE           DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pkTeacherEvaluation PRIMARY KEY (evaluationNum),
    CONSTRAINT uqTeacherEvaluationOnce UNIQUE (registerNum, openSubjectNum),
    CONSTRAINT fkTeacherEvaluationRegisterStudent1 FOREIGN KEY (registerNum, openCurriculumNum) REFERENCES registerStudent (registerNum, openCurriculumNum),
    CONSTRAINT fkTeacherEvaluationOpenSubject2 FOREIGN KEY (openSubjectNum, openCurriculumNum) REFERENCES openSubject (openSubjectNum, openCurriculumNum)
);

-- 교사평가상세 : 교사평가 항목별 점수
--   근거 요구사항 : B-13, D-4
CREATE TABLE teacherEvaluationDetail (
    evaluationNum NUMBER        NOT NULL,
    itemNum       NUMBER        NOT NULL,
    score         NUMBER(1)     NOT NULL,
    CONSTRAINT pkTeacherEvaluationDetail PRIMARY KEY (evaluationNum, itemNum),
    CONSTRAINT fkTeacherEvaluationDetailTeacherEvaluation1 FOREIGN KEY (evaluationNum) REFERENCES teacherEvaluation (evaluationNum),
    CONSTRAINT fkTeacherEvaluationDetailEvaluationItem2 FOREIGN KEY (itemNum) REFERENCES evaluationItem (itemNum),
    CONSTRAINT ckTeacherEvaluationDetailScore CHECK (score BETWEEN 1 AND 5)
);

COMMIT;

------------------------------------------------------------------------------
-- 3. 시퀀스
------------------------------------------------------------------------------

CREATE SEQUENCE seqAccount                   -- 계정(account)
    START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqCurriculum                -- 교육과정(curriculum)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqSubject                   -- 교육과목(subject)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqClassroom                 -- 강의실(강의실)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqBook                      -- 교재(book)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqHoliday                   -- 휴일(holiday)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqOpenCurriculum            -- 개설과정(openCurriculum)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqOpenSubject               -- 개설과목(openSubject)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqRegisterStudent           -- 수강등록(registerStudent)
    START WITH 10001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqApplicant                 -- 지원자(applicant)
    START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqExam                      -- 시험(exam)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqAttendanceModifyHistory   -- 출결수정이력(attendanceModifyHistory)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqCounselLog                -- 상담일지(counselLog)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqBookDistribution          -- 교재배부(bookDistribution)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqJobSeekActivity           -- 취업활동내역(jobSeekActivity)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqReemploymentSupport       -- 재취업지원내역(reemploymentSupport)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqEvaluationItem            -- 교사평가항목(evaluationItem)
    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seqTeacherEvaluation         -- 교사평가(teacherEvaluation)
    START WITH 1 INCREMENT BY 1 NOCACHE;

COMMIT;

------------------------------------------------------------------------------
-- 4. 인덱스
------------------------------------------------------------------------------

-- D-1 : 한 교육생이 동시에 두 과정을 수강할 수 없다.
--       수강중(R) 인 행만 교육생번호의 유일성을 검사하므로
--       수료(C)·중도탈락(D) 이력은 몇 개든 남길 수 있다.
CREATE UNIQUE INDEX idxRegisterActive ON registerStudent
    (CASE WHEN completionCode = 'R' THEN studentNum END);

CREATE INDEX idxAttendanceDate          ON attendance (attendDate);
CREATE INDEX idxRegisterStudentNum      ON registerStudent (studentNum);
CREATE INDEX idxOpenSubjectCourse       ON openSubject (openCurriculumNum);
CREATE INDEX idxOpenSubjectTeacher      ON openSubject (teacherNum, subjectNum);
CREATE INDEX idxStudentScoreSubject     ON studentScore (openSubjectNum);
CREATE INDEX idxCounselLogRegister      ON counselLog (registerNum, counselDate);
CREATE INDEX idxJobActivityRegister     ON jobSeekActivity (registerNum, activityDate);
CREATE INDEX idxTeacherEvalSubject      ON teacherEvaluation (openSubjectNum);

COMMIT;
