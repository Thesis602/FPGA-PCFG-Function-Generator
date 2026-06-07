# Verification Notes

검증은 Vivado simulation/testbench와 실제 시연 결과를 함께 보며 진행했습니다.

## Testbench

`sim/tb_pcfg.vhd`는 top-level PCFG 동작을 확인하기 위한 testbench입니다.

검증 관점:

- reset 이후 초기 상태
- address별 mode 진입
- RAM0/RAM1 read/write
- data transfer
- AD/DA path
- decimation mode
- 8254 clock setting

## 주요 수정 흐름

### 1. Decimation mode state 종료 문제

초기 시연에서 PC mode, reset, 8254, AD/DA는 동작했지만 decimation filter가 동작하지 않았습니다. 확인 결과 decimation state가 원하는 시점에 종료되지 않는 문제가 있었고, FSM과 filter 관련 state를 수정했습니다.

### 2. Filter timing 문제

이후에도 decimation 결과가 정상적이지 않았습니다. filter 내부 timing과 출력 유효 구간을 다시 확인했고, filter 입력/출력 timing에 맞춰 일부 sample을 버리는 방식으로 수정했습니다.

### 3. 8254 divider 문제

모든 mode가 동작한 뒤에도 8254 divider 설정에서 문제가 발생했습니다. 8254 관련 코드와 constraint가 수정되었을 가능성을 보고 새 프로젝트에 최종 코드를 옮긴 뒤, 기존 8254 코드/constraint를 다시 적용해 문제를 정리했습니다.

## 검증에서 얻은 점

- FPGA 설계에서는 state 종료 조건이 하나만 어긋나도 이후 data path가 모두 깨질 수 있습니다.
- filter처럼 pipeline/timing이 있는 블록은 입력 개수와 출력 유효 구간을 함께 봐야 합니다.
- IP/reference block을 통합할 때는 직접 작성한 controller와 외부 block의 timing/constraint 경계를 분리해서 확인해야 합니다.
- testbench는 단순 성공 여부보다 "어느 state에서 어느 enable이 열렸는가"를 보기 위한 도구로 써야 합니다.

## 제한 사항

- 모든 가능한 입력 조합과 corner case를 exhaustive하게 검증한 것은 아닙니다.
- 이 저장소에는 Vivado generated IP core와 bitstream이 포함되어 있지 않습니다.
- 따라서 현재 공개본은 설계 구조 검토용이며, 완전한 재현 빌드 archive는 아닙니다.
