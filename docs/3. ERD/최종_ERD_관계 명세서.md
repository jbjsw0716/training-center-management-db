# 최종 ERD 관계 명세서

> 기준 파일: `2조_DDL_SCRIPT.sql`  
> DBMS: Oracle / 모델: 논리명·물리명 통합 표시 / 작성 도구: eXERD

## 1. 판정 기준

- **식별 관계**: FK를 구성하는 모든 자식 컬럼이 자식 PK에 포함되는 관계
- **비식별 관계**: FK 컬럼 전체가 자식 PK에 포함되지 않는 관계
- **필수 관계**: FK 컬럼이 모두 `NOT NULL`인 관계
- **선택 관계**: FK 컬럼 중 하나 이상이 NULL을 허용하는 관계
- 부모 입장에서 자식의 최소 개수는 DDL만으로 보장되지 않으므로 모두 `0`으로 판단
- 관계 수는 물리 FK 제약조건 단위로 계산

## 2. 모델 요약

- 테이블: **33개**
- 전체 관계: **44개**
- 식별 관계: **10개**
- 비식별 관계: **34개**

## 3. 관계 상세

| No | 부모 테이블 | 자식 테이블 | FK 제약조건 | 컬럼 매핑 | 구분 | 카디널리티 | 자식 참여 |
|---:|---|---|---|---|---|---|---|
| 1 | 사용자역할<br>`userRole` | 계정<br>`account` | `fkAccountUserRole1` | `roleCode` → `roleCode` | **비식별** | 1 : 0..N | 필수 |
| 2 | 계정<br>`account` | 관리자<br>`admin` | `fkAdminAccount1` | `adminNum` → `accountNum`, `roleCode` → `roleCode` | **비식별** | 1 : 0..1 | 필수 |
| 3 | 계정<br>`account` | 교사<br>`teacher` | `fkTeacherAccount1` | `teacherNum` → `accountNum`, `roleCode` → `roleCode` | **비식별** | 1 : 0..1 | 필수 |
| 4 | 계정<br>`account` | 교육생<br>`student` | `fkStudentAccount1` | `studentNum` → `accountNum`, `roleCode` → `roleCode` | **비식별** | 1 : 0..1 | 필수 |
| 5 | 교사<br>`teacher` | 강의가능과목<br>`teachableSubject` | `fkTeachableSubjectTeacher1` | `teacherNum` → `teacherNum` | **식별** | 1 : 0..N | 필수 |
| 6 | 교육 과목<br>`subject` | 강의가능과목<br>`teachableSubject` | `fkTeachableSubjectSubject2` | `subjectNum` → `subjectNum` | **식별** | 1 : 0..N | 필수 |
| 7 | 교육 과정<br>`curriculum` | 과정별과목구성<br>`subjectOfCurriculum` | `fkSubjectOfCurriculumCurriculum1` | `curriculumNum` → `curriculumNum` | **식별** | 1 : 0..N | 필수 |
| 8 | 교육 과목<br>`subject` | 과정별과목구성<br>`subjectOfCurriculum` | `fkSubjectOfCurriculumSubject2` | `subjectNum` → `subjectNum` | **식별** | 1 : 0..N | 필수 |
| 9 | 교육 과정<br>`curriculum` | 개설과정<br>`openCurriculum` | `fkOpenCurriculumCurriculum1` | `curriculumNum` → `curriculumNum` | **비식별** | 1 : 0..N | 필수 |
| 10 | 강의실<br>`classroom` | 개설과정<br>`openCurriculum` | `fkOpenCurriculumClassroom2` | `classroomNum` → `classroomNum` | **비식별** | 1 : 0..N | 필수 |
| 11 | 개설과정<br>`openCurriculum` | 개설과목<br>`openSubject` | `fkOpenSubjectOpenCurriculum1` | `openCurriculumNum` → `openCurriculumNum`, `curriculumNum` → `curriculumNum` | **비식별** | 1 : 0..N | 필수 |
| 12 | 과정별과목구성<br>`subjectOfCurriculum` | 개설과목<br>`openSubject` | `fkOpenSubjectSubjectOfCurriculum2` | `curriculumNum` → `curriculumNum`, `subjectNum` → `subjectNum` | **비식별** | 1 : 0..N | 필수 |
| 13 | 강의가능과목<br>`teachableSubject` | 개설과목<br>`openSubject` | `fkOpenSubjectTeachableSubject3` | `teacherNum` → `teacherNum`, `subjectNum` → `subjectNum` | **비식별** | 1 : 0..N | 필수 |
| 14 | 개설과목<br>`openSubject` | 개설과목교재<br>`openSubjectBook` | `fkOpenSubjectBookOpenSubject1` | `openSubjectNum` → `openSubjectNum` | **식별** | 1 : 0..N | 필수 |
| 15 | 교재<br>`book` | 개설과목교재<br>`openSubjectBook` | `fkOpenSubjectBookBook2` | `bookNum` → `bookNum` | **식별** | 1 : 0..N | 필수 |
| 16 | 개설과정<br>`openCurriculum` | 수강등록<br>`registerStudent` | `fkRegisterStudentOpenCurriculum1` | `openCurriculumNum` → `openCurriculumNum` | **비식별** | 1 : 0..N | 필수 |
| 17 | 교육생<br>`student` | 수강등록<br>`registerStudent` | `fkRegisterStudentStudent2` | `studentNum` → `studentNum` | **비식별** | 1 : 0..N | 필수 |
| 18 | 수료구분코드<br>`completionStatus` | 수강등록<br>`registerStudent` | `fkRegisterStudentCompletionStatus3` | `completionCode` → `completionCode` | **비식별** | 1 : 0..N | 필수 |
| 19 | 개설과정<br>`openCurriculum` | 지원자<br>`applicant` | `fkApplicantOpenCurriculum1` | `openCurriculumNum` → `openCurriculumNum` | **비식별** | 1 : 0..N | 필수 |
| 20 | 관리자<br>`admin` | 지원자<br>`applicant` | `fkApplicantAdmin2` | `interviewerNum` → `adminNum` | **비식별** | 1 : 0..N | 선택 |
| 21 | 수강등록<br>`registerStudent` | 지원자<br>`applicant` | `fkApplicantRegisterStudent3` | `registerNum` → `registerNum`, `openCurriculumNum` → `openCurriculumNum` | **비식별** | 1 : 0..1 | 선택 |
| 22 | 개설과목<br>`openSubject` | 시험<br>`exam` | `fkExamOpenSubject1` | `openSubjectNum` → `openSubjectNum` | **비식별** | 1 : 0..N | 필수 |
| 23 | 시험구분코드<br>`examType` | 시험<br>`exam` | `fkExamExamType2` | `examTypeCode` → `examTypeCode` | **비식별** | 1 : 0..N | 필수 |
| 24 | 수강등록<br>`registerStudent` | 성적<br>`studentScore` | `fkStudentScoreRegisterStudent1` | `registerNum` → `registerNum`, `openCurriculumNum` → `openCurriculumNum` | **비식별** | 1 : 0..N | 필수 |
| 25 | 개설과목<br>`openSubject` | 성적<br>`studentScore` | `fkStudentScoreOpenSubject2` | `openSubjectNum` → `openSubjectNum`, `openCurriculumNum` → `openCurriculumNum` | **비식별** | 1 : 0..N | 필수 |
| 26 | 수강등록<br>`registerStudent` | 출결<br>`attendance` | `fkAttendanceRegisterStudent1` | `registerNum` → `registerNum` | **식별** | 1 : 0..N | 필수 |
| 27 | 근태상황코드<br>`attendanceStatus` | 출결<br>`attendance` | `fkAttendanceAttendanceStatus2` | `manualStatusCode` → `statusCode` | **비식별** | 1 : 0..N | 선택 |
| 28 | 출결<br>`attendance` | 출결수정이력<br>`attendanceModifyHistory` | `fkAttendanceModifyHistoryAttendance1` | `registerNum` → `registerNum`, `attendDate` → `attendDate` | **비식별** | 1 : 0..N | 필수 |
| 29 | 근태상황코드<br>`attendanceStatus` | 출결수정이력<br>`attendanceModifyHistory` | `fkAttendanceModifyHistoryAttendanceStatus2` | `beforeStatusCode` → `statusCode` | **비식별** | 1 : 0..N | 필수 |
| 30 | 근태상황코드<br>`attendanceStatus` | 출결수정이력<br>`attendanceModifyHistory` | `fkAttendanceModifyHistoryAttendanceStatus3` | `afterStatusCode` → `statusCode` | **비식별** | 1 : 0..N | 필수 |
| 31 | 계정<br>`account` | 출결수정이력<br>`attendanceModifyHistory` | `fkAttendanceModifyHistoryAccount4` | `modifierNum` → `accountNum`, `modifierRole` → `roleCode` | **비식별** | 1 : 0..N | 필수 |
| 32 | 수강등록<br>`registerStudent` | 상담일지<br>`counselLog` | `fkCounselLogRegisterStudent1` | `registerNum` → `registerNum` | **비식별** | 1 : 0..N | 필수 |
| 33 | 계정<br>`account` | 상담일지<br>`counselLog` | `fkCounselLogAccount2` | `counselorNum` → `accountNum`, `counselorRole` → `roleCode` | **비식별** | 1 : 0..N | 필수 |
| 34 | 수강등록<br>`registerStudent` | 교재배부<br>`bookDistribution` | `fkBookDistributionRegisterStudent1` | `registerNum` → `registerNum` | **비식별** | 1 : 0..N | 필수 |
| 35 | 개설과목교재<br>`openSubjectBook` | 교재배부<br>`bookDistribution` | `fkBookDistributionOpenSubjectBook2` | `openSubjectNum` → `openSubjectNum`, `bookNum` → `bookNum` | **비식별** | 1 : 0..N | 필수 |
| 36 | 수강등록<br>`registerStudent` | 취업현황<br>`employment` | `fkEmploymentRegisterStudent1` | `registerNum` → `registerNum` | **식별** | 1 : 0..1 | 필수 |
| 37 | 고용형태코드<br>`employmentType` | 취업현황<br>`employment` | `fkEmploymentEmploymentType2` | `employmentTypeCode` → `employmentTypeCode` | **비식별** | 1 : 0..N | 선택 |
| 38 | 수강등록<br>`registerStudent` | 취업활동내역<br>`jobSeekActivity` | `fkJobSeekActivityRegisterStudent1` | `registerNum` → `registerNum` | **비식별** | 1 : 0..N | 필수 |
| 39 | 수강등록<br>`registerStudent` | 재취업지원내역<br>`reemploymentSupport` | `fkReemploymentSupportRegisterStudent1` | `registerNum` → `registerNum` | **비식별** | 1 : 0..N | 필수 |
| 40 | 관리자<br>`admin` | 재취업지원내역<br>`reemploymentSupport` | `fkReemploymentSupportAdmin2` | `adminNum` → `adminNum` | **비식별** | 1 : 0..N | 필수 |
| 41 | 수강등록<br>`registerStudent` | 교사평가<br>`teacherEvaluation` | `fkTeacherEvaluationRegisterStudent1` | `registerNum` → `registerNum`, `openCurriculumNum` → `openCurriculumNum` | **비식별** | 1 : 0..N | 필수 |
| 42 | 개설과목<br>`openSubject` | 교사평가<br>`teacherEvaluation` | `fkTeacherEvaluationOpenSubject2` | `openSubjectNum` → `openSubjectNum`, `openCurriculumNum` → `openCurriculumNum` | **비식별** | 1 : 0..N | 필수 |
| 43 | 교사평가<br>`teacherEvaluation` | 교사평가상세<br>`teacherEvaluationDetail` | `fkTeacherEvaluationDetailTeacherEvaluation1` | `evaluationNum` → `evaluationNum` | **식별** | 1 : 0..N | 필수 |
| 44 | 교사평가항목<br>`evaluationItem` | 교사평가상세<br>`teacherEvaluationDetail` | `fkTeacherEvaluationDetailEvaluationItem2` | `itemNum` → `itemNum` | **식별** | 1 : 0..N | 필수 |

## 4. N:M 해소 테이블

| 원래 관계 | 해소 테이블 | PK | 관계 성격 |
|---|---|---|---|
| 교사 ↔ 교육 과목 | `teachableSubject` | `(teacherNum, subjectNum)` | 양쪽 모두 식별 |
| 교육 과정 ↔ 교육 과목 | `subjectOfCurriculum` | `(curriculumNum, subjectNum)` | 양쪽 모두 식별 |
| 개설과목 ↔ 교재 | `openSubjectBook` | `(openSubjectNum, bookNum)` | 양쪽 모두 식별 |
| 수강등록 ↔ 개설과목 | `studentScore` | `(registerNum, openSubjectNum)` | 현재 복합 FK 전체에 `openCurriculumNum`이 포함되어 물리 FK 기준 비식별 |
| 교사평가 ↔ 평가항목 | `teacherEvaluationDetail` | `(evaluationNum, itemNum)` | 양쪽 모두 식별 |

## 5. eXERD 작성 시 주의사항

1. `openCurriculum(openCurriculumNum, curriculumNum)`과 `registerStudent(registerNum, openCurriculumNum)`, `openSubject(openSubjectNum, openCurriculumNum)`은 복합 FK 참조를 위한 UK이므로 삭제하지 않습니다.
2. `studentScore`의 두 복합 FK는 동일 개설과정 소속 여부를 보장하지만, FK 전체가 PK에 포함되지 않으므로 eXERD에서는 비식별선으로 표시합니다.
3. `admin`, `teacher`, `student`는 계정 서브타입 성격이지만 FK에 `roleCode`가 추가되어 있고 자식 PK에는 포함되지 않으므로 물리 모델에서는 비식별 관계입니다.
4. NULL 허용 FK인 `applicant.interviewerNum`, `applicant.registerNum`, `attendance.manualStatusCode`, `employment.employmentTypeCode`는 선택 관계로 표시합니다.
5. CHECK 제약조건과 함수 기반 유일 인덱스 `idxRegisterActive`는 관계선이 아니라 테이블 제약/인덱스 속성으로 관리합니다.

## 6. CHECK 제약조건 목록

| 테이블 | 제약조건 | 조건 |
|---|---|---|
| 사용자역할<br>`userRole` | `ckUserRoleCode` | `(roleCode IN ('A', 'T', 'S'))` |
| 관리자<br>`admin` | `ckAdminRole` | `(roleCode = 'A')` |
| 교사<br>`teacher` | `ckTeacherRole` | `(roleCode = 'T')` |
| 교육생<br>`student` | `ckStudentRole` | `(roleCode = 'S')` |
| 교육 과정<br>`curriculum` | `ckCurriculumMonths` | `(standardMonths IN (6, 7))` |
| 강의실<br>`classroom` | `ckClassroomCapacity` | `(capacity BETWEEN 1 AND 30)` |
| 휴일<br>`holiday` | `ckHolidayDate` | `(holidayDate = TRUNC(holidayDate))` |
| 개설과정<br>`openCurriculum` | `ckOpenCurriculumPeriod` | `(curriculumStartDate <= curriculumEndDate)` |
| 개설과목<br>`openSubject` | `ckOpenSubjectPeriod` | `(subjectStartDate <= subjectEndDate)` |
| 개설과목<br>`openSubject` | `ckOpenSubjectPoints` | `((attendancePoint IS NULL AND writtenPoint IS NULL AND practicalPoint IS NULL) OR (attendancePoint IS NOT NULL AND writtenPoint IS NOT NULL AND practicalPoint IS NOT NULL AND attendancePoint BETWEEN 20 AND 100 AND writtenPoint BETWEEN 0 AND 100 AND practicalPoint BETWEEN 0 AND 100 AND attendancePoint + writtenPoint + practicalPoint = 100))` |
| 수료구분코드<br>`completionStatus` | `ckCompletionStatusCode` | `(completionCode IN ('R', 'C', 'D'))` |
| 수강등록<br>`registerStudent` | `ckRegisterStudentCompdate` | `((completionCode = 'R' AND completionDate IS NULL) OR (completionCode <> 'R' AND completionDate IS NOT NULL))` |
| 수강등록<br>`registerStudent` | `ckRegisterStudentCompletionDate` | `(completionDate IS NULL OR completionDate >= registerDate)` |
| 지원자<br>`applicant` | `ckApplicantScore` | `(interviewScore IS NULL OR interviewScore BETWEEN 0 AND 100)` |
| 지원자<br>`applicant` | `ckApplicantPass` | `(passYn IS NULL OR passYn IN ('Y', 'N'))` |
| 지원자<br>`applicant` | `ckApplicantTransfer` | `(registerNum IS NULL OR passYn = 'Y')` |
| 지원자<br>`applicant` | `ckApplicantInterview` | `(passYn IS NULL OR (interviewDate IS NOT NULL AND interviewScore IS NOT NULL AND interviewerNum IS NOT NULL))` |
| 지원자<br>`applicant` | `ckApplicantIntdate` | `(interviewDate IS NULL OR interviewDate >= applyDate)` |
| 시험구분코드<br>`examType` | `ckExamTypeCode` | `(examTypeCode IN ('W', 'P'))` |
| 시험<br>`exam` | `ckExamFile` | `((questionFileName IS NULL AND fileRegisterDate IS NULL) OR (questionFileName IS NOT NULL AND fileRegisterDate IS NOT NULL))` |
| 성적<br>`studentScore` | `ckStudentScoreRange` | `((attendanceScore IS NULL OR attendanceScore BETWEEN 0 AND 100) AND (writtenScore IS NULL OR writtenScore BETWEEN 0 AND 100) AND (practicalScore IS NULL OR practicalScore BETWEEN 0 AND 100))` |
| 근태상황코드<br>`attendanceStatus` | `ckAttendanceStatusCode` | `(statusCode IN ('P', 'L', 'E', 'A', 'O', 'S', 'X'))` |
| 근태상황코드<br>`attendanceStatus` | `ckAttendanceStatusAutojudge` | `(autoJudgeYn IN ('Y', 'N'))` |
| 출결<br>`attendance` | `ckAttendanceTime` | `(checkInTime IS NULL OR checkOutTime IS NULL OR checkInTime <= checkOutTime)` |
| 출결<br>`attendance` | `ckAttendanceDate` | `(attendDate = TRUNC(attendDate))` |
| 출결<br>`attendance` | `ckAttendanceIndate` | `(checkInTime IS NULL OR TRUNC(checkInTime) = attendDate)` |
| 출결<br>`attendance` | `ckAttendanceOutdate` | `(checkOutTime IS NULL OR TRUNC(checkOutTime) = attendDate)` |
| 출결수정이력<br>`attendanceModifyHistory` | `ckAttendanceModifyHistoryRole` | `(modifierRole IN ('A', 'T'))` |
| 출결수정이력<br>`attendanceModifyHistory` | `ckAttendanceModifyHistoryChanged` | `(beforeStatusCode <> afterStatusCode)` |
| 출결수정이력<br>`attendanceModifyHistory` | `ckAttendanceModifyHistoryDate` | `(modifyDateTime >= attendDate)` |
| 상담일지<br>`counselLog` | `ckCounselLogRole` | `(counselorRole IN ('A', 'T'))` |
| 교재배부<br>`bookDistribution` | `ckBookDistributionReceive` | `(receiveYn IN ('Y', 'N'))` |
| 고용형태코드<br>`employmentType` | `ckEmploymentTypeCode` | `(employmentTypeCode IN ('F', 'C', 'L', 'E'))` |
| 취업현황<br>`employment` | `ckEmploymentEmpyn` | `(employmentYn IN ('Y', 'N'))` |
| 취업현황<br>`employment` | `ckEmploymentInsyn` | `(insuranceYn IN ('Y', 'N'))` |
| 취업현황<br>`employment` | `ckEmploymentEmpinfo` | `((employmentYn = 'N' AND employmentDate IS NULL AND companyName IS NULL AND jobTitle IS NULL AND employmentTypeCode IS NULL) OR (employmentYn = 'Y' AND employmentDate IS NOT NULL AND companyName IS NOT NULL AND jobTitle IS NOT NULL AND employmentTypeCode IS NOT NULL))` |
| 취업현황<br>`employment` | `ckEmploymentInsdate` | `((insuranceYn = 'N' AND insuranceDate IS NULL) OR (insuranceYn = 'Y' AND insuranceDate IS NOT NULL))` |
| 취업현황<br>`employment` | `ckEmploymentInsvsemp` | `(insuranceYn = 'N' OR employmentYn = 'Y')` |
| 교사평가항목<br>`evaluationItem` | `ckEvaluationItemUse` | `(useYn IN ('Y', 'N'))` |
| 교사평가상세<br>`teacherEvaluationDetail` | `ckTeacherEvaluationDetailScore` | `(score BETWEEN 1 AND 5)` |
