# 교육센터 운영 관리 시스템

과정 개설에서 수강 등록, 출결, 성적, 수료까지 교육센터 운영을 관계형 데이터베이스로 모델링한 쌍용교육센터 2차 팀 프로젝트입니다.

| 구분 | 내용 |
| --- | --- |
| 기간 | 2026.08.21 ~ 2026.08.26 |
| 구성 | 5인 팀 |
| 담당 | 팀장으로 요구사항 정리, 팀과 함께 ERD·DDL 설계 |
| 기술 | Oracle 21c XE, ANSI SQL, PL/SQL, SQL Developer, eXERD |

## 설계에서 다룬 문제

- 교육과정 정보와 실제 개설 일정을 나누고, 개설 과정에 수강·출결·성적 기록을 연결했습니다.
- 과정 번호·강의실 번호·시작일에 복합 고유 제약을 걸어 같은 일정을 다시 등록하는 일을 막았습니다.
- 수강 중인 행에만 적용되는 함수 기반 고유 인덱스를 사용해 한 교육생의 동시 수강을 제한했습니다. 수강 정원 검증은 등록 흐름의 별도 규칙입니다.
- 출결 상세·과정 이력·성적·수료율 등의 운영 지표를 조회하는 뷰를 작성했습니다.

| 파일 | 내용 |
| --- | --- |
| [ERD 관계 명세서](docs/erd-relationships.md) | FK 기준 33개 테이블의 관계 |
| [01_schema.sql](sql/01_schema.sql) | 테이블, 제약조건, 시퀀스, 인덱스 |
| [02_demo_data.sql](sql/02_demo_data.sql) | 가상 과정·수강·출결 데이터 |
| [03_views.sql](sql/03_views.sql) | 운영 조회용 뷰 21개 |
| [04_examples.sql](sql/04_examples.sql) | 업무 조회 예제와 개설 일정 중복 검증 |

## 설계·발표 자료

| 자료 | 내용 |
| --- | --- |
| [요구분석서](docs/1.%20%EC%9A%94%EA%B5%AC%EB%B6%84%EC%84%9D%EC%84%9C/%EC%B5%9C%EC%A2%85_%EC%9A%94%EA%B5%AC%EB%B6%84%EC%84%9D%EC%84%9C.pdf) · [전체 순서도](docs/2.%20%EC%88%9C%EC%84%9C%EB%8F%84/%EC%B5%9C%EC%A2%85_%EC%A0%84%EC%B2%B4%20%EC%88%9C%EC%84%9C%EB%8F%84.png) | 관리자·교사·교육생의 업무 흐름 |
| [최종 ERD](docs/3.%20ERD/%EC%B5%9C%EC%A2%85_ERD.pdf) · [테이블 정의서](docs/4.%20%ED%85%8C%EC%9D%B4%EB%B8%94%20%EC%A0%95%EC%9D%98%EC%84%9C%28DDL%29/%EC%B5%9C%EC%A2%85_DDL_%ED%85%8C%EC%9D%B4%EB%B8%94%20%EC%A0%95%EC%9D%98%EC%84%9C.pdf) | 테이블 구조와 무결성 제약 |
| [DB 객체 정의서](docs/7.%20%EC%98%A4%EB%B8%8C%EC%A0%9D%ED%8A%B8%20%EC%8A%A4%ED%81%AC%EB%A6%BD%ED%8A%B8%28PLSQL%29/%EC%B5%9C%EC%A2%85_DB%20Object%20%EC%8A%A4%ED%81%AC%EB%A6%BD%ED%8A%B8%28PL-SQL%29.pdf) | 출결, 성적, 수료율 등 운영 조회 뷰 |
| [팀 발표 자료](docs/8.%20%EB%B0%9C%ED%91%9C%20PPT/%EC%B5%9C%EC%A2%85_2%EC%A1%B0_%EB%B0%9C%ED%91%9C_%EA%B3%B5%EA%B0%9C%EC%9A%A9.pdf) · [포트폴리오 요약](docs/9.%20%ED%8F%AC%ED%8A%B8%ED%8F%B4%EB%A6%AC%EC%98%A4/%EC%B5%9C%EC%A2%85%20%EC%9A%94%EC%95%BD%EB%B3%B8_%EA%B3%B5%EA%B0%9C%EC%9A%A9.pdf) | 설계 결과와 구현 요약 |

발표 자료와 요약본은 교육생 조회 화면을 가린 공개용 PDF입니다. 실행 예제는 아래 `sql/` 경로의 가상 데이터를 사용합니다.

## 실행

Oracle 21c XE의 빈 실습 스키마에 연결한 뒤 SQL Developer의 스크립트 실행(F5) 또는 SQL*Plus에서 아래 순서로 실행합니다.

~~~sql
@sql/01_schema.sql
@sql/02_demo_data.sql
@sql/03_views.sql
@sql/04_examples.sql
~~~

공개판은 새 스키마에서 시작할 수 있도록 원본의 초기화용 삭제 단계를 덜어냈습니다. 가상 데이터와 조회 예제로 과정 개설, 수강 이력, 출결 및 수료 집계를 재현할 수 있습니다.
