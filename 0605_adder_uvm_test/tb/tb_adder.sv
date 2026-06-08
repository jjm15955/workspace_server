// UVM 매크로 라이브러리 포함. `uvm_info, `uvm_error 같은 명령어 쓸 수 있게 해줌
`include "uvm_macros.svh"
// UVM 패키지 안에 있는 모든 것을 가져옴. uvm_sequence_item 같은 클래스들 쓸 수 있게 해줌
import uvm_pkg::*;

// adder_intf 라는 이름의 인터페이스 설계도 정의
// 인터페이스 = 드라이버, 모니터, DUT 가 공통으로 쓰는 신호선 묶음
interface adder_intf;
	// DUT에 넣을 값
	logic [7:0] a;
	// DUT에 넣을 값
	logic [7:0] b;
	// DUT가 계산한 결과값
	logic [8:0] y;
endinterface //adder_intf/

// adder_seq_item 클래스 정의
// extends UVM_sequence_item = UVM 데이터 패킷 틀을 가져다가 내 입맛대로 확장
// 이 클래스가 드라이버한테 전달할 데이터를 담는 그릇 역할
class adder_seq_item extends uvm_sequence_item;

// rand = randomize() 호출하면 자동으로 랜덤값 생성
// 드라이버가 DUT에 꽂을 입력값
rand logic [7:0] a;
rand logic [7:0] b;
// rand 없음 = 랜덤 생성 안 함
// DUT가 계산한 결과를 모니터가 읽어서 여기에 저장
logic [8:0] y;

	// 이 클래스로 객체를 만들 때 자동으로 실행되는 함수.
	// string name = "adder_seq_item" = type_id::create() 호출할 때
	// 이름을 안 넣으면 기본으로 "adder_seq_item" 사용하겠다는 뜻
	// 예) adder_seq_item::type_id::create()        → 이름 = "adder_seq_item" (기본값)
    // 예) adder_seq_item::type_id::create("MY_ITEM") → 이름 = "MY_ITEM"
	function new(string name = "adder_seq_item");
		// create("SEQ_ITEM") 으로 객체가 만들어지는 순간 자동 실행됨.
        // 내 객체 안에 있는 부모(uvm_sequence_item) 부분도 같이 초기화시켜주는 것.
        // 이 한 줄 없으면 부모 부분이 초기화가 안 돼서 UVM 내부에서 에러남.
		super.new(name);
	endfunction

	// "adder_seq_item 클래스를 팩토리 명단에 올린다" 는 구간 시작.
    // 팩토리 명단에 올려야 나중에 create()로 객체를 만들 수 있음.
	`uvm_object_utils_begin(adder_seq_item) // 이 클래스 안에
		// a 변수를 UVM이 알아볼 수 있게 등록.
		// 이걸 해야 print()로 출력하거나 copy()로 복사할 때 a 값이 제대로 처리됨.
		`uvm_field_int(a, UVM_DEFAULT) // a가 있고
		// b 변수를 UVM이 알아볼 수 있게 등록.
		`uvm_field_int(b, UVM_DEFAULT) // b가 있고
		// b 변수를 UVM이 알아볼 수 있게 등록.
		`uvm_field_int(y, UVM_DEFAULT) // y가 있어
	// 구간 끝.
	`uvm_object_utils_end
endclass

// adder_seq 라는 클래스를 만든다.
// extends uvm_sequence = UVM이 미리 만들어둔 "시퀀스 틀"을 가져다 쓴다.
// 시퀀스 = 드라이버한테 데이터를 어떤 순서로 보낼지 정의하는 것.
class adder_seq extends uvm_sequence;

	// 팩토리 명단에 adder_seq 클래스 등록.
	// uvm_object_utils_begin/end랑 같은 역할인데
	// 등록할 변수(a,b,y 같은 것)가 없으면 이렇게 한 줄로 씀.
	`uvm_object_utils(adder_seq)

	// adder_seq_item 타입의 변수 선언
	// 아직 객체는 없고 변수만 선언된 상태 (빈 이름표만 있는 것)
	adder_seq_item a_seq_item; // adder_seq_item 담을 그릇 선언

	// 객체 만들 때 자동으로 실행되는 함수
	// 이름 안 넣으면 기본값 "adder_seq" 사용
	function new(string name = "adder_seq");
		// 부모(uvm_sequence) 부분도 같이 초기화
		super.new(name);
	endfunction

	// virtual = 나중에 자식 클래스에서 body()를 다르게 바꾸고 싶을 때 덮어쓸 수 있게 열어두는 것
	// task = @(posedge clk) 같은 시간 대기가 필요해서 function 대신 task 사용
	// body() = a_seq_start() 호출되는 순간 UVM이 자동으로 실행하는 함수
	//          어떤 데이터를 어떤 순서로 몇 번 드라이버한테 보낼지 정의하는 곳
	virtual task body();
		// 팩토리로 adder_seq_item 객체를 실제로 생성
		// 이 시점에 메모리에 a, b, y 공간이 실제로 생김
		a_seq_item = adder_seq_item::type_id::create("SEQ_ITEM");

		// 아래 블록을 100번 반복
		repeat(100) begin
			// 시퀀서한테 "드라이버 준비됐는지 확인해줘 곧 데이터 보낼게" 알리는 것
			// 드라이버가 준비될 때까지 여기서 기다림
			start_item(a_seq_item);
			// a, b 값을 무작위로 생성
			// 실패하면 (!randomize = false) 아래 에러 출력
			if (!a_seq_item.randomize()) begin
				// 랜덤 생성 실패. 시뮬레이션 중단
				`uvm_error("SEQ_ITEM", "Fail to generate random value!");
			end
			// 로그 출력 UVM_NONE = 항상 출력
			`uvm_info("SEQ", "Data send to Driver", UVM_NONE);
			// a_seq_item을 시퀀서를 통해 드라이버한테 실제로 전달
			// 드라이버가 item_done() 할 때까지 여기서 기다림
			finish_item(a_seq_item);
		end
	endtask 
endclass

// adder_drv 클래스 정의
// extends uvm_dirver#(adder_seq_item) = UVM 드라이버 틀을 가져다 씀
// #(adder_seq_item) = 이 드라이버는 adder_seq_item 을 다루는 드라이버야 라고 명시
class adder_drv extends uvm_driver #(adder_seq_item);

	// 팩토리 명단에 addre_drv 등록
	// 이게 있어야 type_id::create()로 객체 만들 수 있음
	`uvm_component_utils(adder_drv)

	// 실제 신호선(adder_if)을 나중에 담을 그릇 선언
	// 지금은 그릇만 있고 안에 아무것도 없음
	// build_phase에서 config_db 창고에서 꺼낸 adder_if를 여기에 담음
	virtual adder_intf adder_if;

	// 시퀀서에서 받아올 데이터(a_seq)를 담을 그릇 선언
	// 지금은 그릇만 있고 안에 아무것도 없음
	adder_seq_item a_seq_item;

	// 이 클래스로 객체를 만들 때 자동 실행으로 실행되는 함수.
	// string name = "adder_drv" = 이름 안 넣으면 기본값 "adder_drv" 사용
	// uvm_component c = 이 드라이버를 만든 부모가 누구인지 받아오는 것
	// 				     agent가 드라이버를 만드니까 여기서 c = agent
	function new(string name = "adder_drv", uvm_component c);
		// 부모 클래스(uvm_driver) 부분도 같이 초기화
		// name과 c(부모가 누구인지)를 부모한테 넘겨줌
		// 이 한 줄 없으면 UVM 내부에서 에러남
		super.new(name, c);
	endfunction

	// 시뮬레이션 시작 전에 UVM이 자동으로 호출하는 초기화 함수
	// 객체 생성이나 설정값 가져오기는 여기서 함
	virtual function void build_phase(uvm_phase phase);
		// 부모 클래스의 build_phase 먼저 실행
		super.build_phase(phase);

		// a_seq_item 객체를 실제로 생성
		// a_seq_item 그릇 안에 a, b, y 메모리 공간이 실제로 생김
		// this = 이 객체(adder_drv)가 부모
		a_seq_item = adder_seq_item::type_id::create("SEQ_ITEM", this);
		// config_db 창고에서 "adder_if" 라는 이름으로 저장된 신호선을 꺼내서
		// 위에서 선언한 adder_if 그릇에 담음
		// != 꺼내오기 실패하면 아래 fatal 에러 실행
		if (!uvm_config_db#(virtual adder_intf)::get(this, "", "adder_if", adder_if)) begin
			// 시뮬레이션 즉시 강제 종료되는 가장 심각한 에러
			// get_name() = 이 컴포넌트 이름("adder_drv")을 반환
			`uvm_fatal(get_name(), "Unable to access adder interface.")
		end
		endfunction

		// 실제 시뮬레이션이 돌아가는 동안 실행되는 함수
		// 시간이 흐르는 구간. task라서 #10 같은 시간 대기 가능
		virtual task run_phase(uvm_phase phase);
			// 콘솔에 텍스트 출력. UVM 형식 없이 순수하게 텍스트만 찍힘
			$display("Display run phase");
			// 시뮬레이션이 끝날 때까지 무한 반복
			forever begin
				// 시퀀서한테서 다음 a_seq_item을 받아옴
				// 시퀀스가 finish_item() 하기 전까지 여기서 대기
				seq_item_port.get_next_item(a_seq_item);
				// a_seq_item 안에 있는 a 값을 실제 신호선 adder_if.a에 꽂음
				adder_if.a <= a_seq_item.a;
				// a_seq_item 안에 있는 b 값을 실제 신호선 adder_if.b에 꽂음
				adder_if.b <= a_seq_item.b;
				#10;
				// 시퀀서한테 "이 아이템 다 처리했어!" 알림
				// 이걸 해야 시퀀스의 finish_item() 이 풀려서 다음 아이템이 옴
				seq_item_port.item_done();
			end
		endtask
endclass

// adder_mon 클래스 정의
// extends uvm_monitor = UVM이 만들어둔 모니터 틀을 가져다 씀
// 모니터 = DUT 신호를 몰래 관찰해서 스코어보드로 전달하는 역할
class adder_mon extends uvm_monitor;
	// 팩토리 명단에 adder_mon 클래스 등록
	`uvm_component_utils(adder_mon)

	// 스코어보드로 데이터를 보내는 출력구 선언
	// #(adder_seq_item) = 이 포트는 adder_seq_item 타입을 전송함
	// 지금 그릇만 있고 안에 아무것도 없음
	uvm_analysis_port#(adder_seq_item) send;
	// 실제 신호선을 나중에 담을 그릇 선언
	// build_phase 에서 config_db 창고에서 꺼내서 여기에 담음
	virtual adder_intf adder_if;
	// 관찰한 신호값을 담을 그릇 선언
	// 지금은 그릇만 있고 안에 아무것도 없음
	adder_seq_item a_seq_item;

	// 객체 만들 때 자동으로 실행되는 함수
	// uvm_component c = 이 모니터를 만든 부모가 누구인지 받아오는 것 (agent)
	function new(string name = "adder_mon", uvm_component c);
		// 부모 클래스(uvm_monitor) 부분도 같이 초기화
		super.new(name, c);
		// send 포트 객체를 실제로 생성
		// "send"는 포트 이름, this는 이 모니터가 부모
		// new() 안에서 생성하는 이유 = 포트는 build_phase 전에 만들어져도 됨
		send = new("send", this);
	endfunction

	// 시뮬레이션 시작 전 초기화 단계
	virtual function void build_phase(uvm_phase phase);
		// 부모 클래스의 build_phase 먼저 실행
		super.build_phase(phase);
		// a_seq_item 객체를 실제로 생성
		// 관찰한 신호값을 담을 공간이 메모리에 실제로 생김
		a_seq_item = adder_seq_item::type_id::create("SEQ_ITEM", this); // make instance
		// config_db 창고에서 "adder_if"라는 이름으로 저장된 신호선을 꺼내서
		// 위에서 선언한 adder_if 그릇에 담음
		// 못찾으면 fatal 에러 -> 시뮬레이션 즉시 강제 종료
		if (!uvm_config_db#(virtual adder_intf)::get(this, "", "adder_if", adder_if)) begin
			`uvm_fatal(get_name(), "Unable to access adder interface")
		end
		endfunction

	// 실제 시뮬레이션이 돌아가는 동안 실행되는 함수
	virtual task run_phase(uvm_phase phase);
		// 시뮬레이션이 끝날 때까지 무한 반복
		forever begin
			#10;
			// 신호선에서 a 값을 읽어서 a_seq_item에 저장
			a_seq_item.a = adder_if.a;
			// 신호선에서 b 값을 읽어서 a_seq_item에 저장
			a_seq_item.b = adder_if.b;
			// 신호선에서 DUT가 계산한 결과값 y를 읽어서 a_seq_item에 저장
			a_seq_item.y = adder_if.y;
			// 로그 출력. UVM_LOW = 기본 상세도에서도 출력되는 레벨
			`uvm_info("MON", "Send data to Scoreboard", UVM_LOW);
			// send 포트를 통해 a_seq_item을 스코어보드로 전달
			// write() = 포트에 데이터를 밀어 넣는 함수
			// 이게 호출되면 스코어보드의 write()가 자동으로 실행됨
			send.write(a_seq_item);
		end
	endtask
endclass

// Scoreboard : Monitor가 보낸 데이터를 받아서 DUT 결과가 맞는지 검사
// Scoreboard 클래스 선언
// uvm_scoreboard를 상속받아 비교기 역할 수행
class adder_scb extends uvm_scoreboard;
	// 팩토리 등록
	// type_id::create()를 사용하기 위해 필요
	`uvm_component_utils(adder_scb)

	// monitor -> scoreboard 연결용 입력 포트
	// monitor에서 send.write(a_seq_item)을 실행하면
	// scoreboard에서 write(adder_seq_item data)가 자동으로 호출됨
	// analysis import 선언
	// monitor가 보내는 transaction을 받는 포트
	// #(전달받을 데이터 타입, 이 포트를 가진 클래스)
	// adder_seq_item : 전달받을 transaction 타입
	// adder_scb : write() 함수가 있는 클래스
	uvm_analysis_imp#(adder_seq_item, adder_scb) recv;

	// 생성자
	function new(string name = "adder_scb", uvm_component c);
		// 부모 클래스 생성자 호출
		super.new(name, c);
		// analysis import 객체 생성
		// "READ" : 포트 이름
		// this : 현재 scoreboard 객체
		recv = new("READ", this);
	endfunction

	// monitor가 send.write()를 호출하면 자동으로 실행되는 함수
	// data 안에는 monitor가 보낸 transaction이 들어있음
	virtual function void write(adder_seq_item data);
		// 로그 출력
		// monitor로부터 데이터 받았다는 메세지
		`uvm_info("SCB", "Data received from Monitor", UVM_LOW);
		// DUT 결과 검사
		// 정답 : a + b
		// DUT 출력 : y
		if (data.a + data.b == data.y) begin
			// 정답이면 PASS 출력
			`uvm_info("SCB", $sformatf("PASS!, a:%0d + b:%0d = y:%0d", data.a, data.b, data.y), UVM_LOW);
		end else begin
			// 틀리면 FAIL 출력
			`uvm_error("SCB", $sformatf("FAIL!, a:%0d + b:%0d = y:%0d", data.a, data.b, data.y));
		end
	endfunction
endclass

// agent : driver 생성, monitor 생성, sequencer 생성, driver <-> sequencer 연결
// agent 클래스 선언
// uvm_agent를 상속 받음
class adder_agent extends uvm_agent;
	// 팩토리 등록
	// type_id::create() 사용 가능
	`uvm_component_utils(adder_agent)

	// monitor 핸들 선언
	adder_mon a_mon;
	// driver 핸들 선언
	adder_drv a_drv;
	// sequencer 생성
	// sequencer는 sequence가 만든 transaction을 driver에게 전달하는 중간 역할
	uvm_sequencer#(adder_seq_item) a_sqr;

	// 생성자
	function new(string name = "adder_agent", uvm_component c);
		// 부모 생성자 호출
		super.new(name, c);
	endfunction

	// build phase : 컴포넌트 생성 단계
	virtual function void build_phase(uvm_phase phase);
		// 부모 build_phase 실행
		super.build_phase(phase);
		// monitor 생성 => 이름 : MON, 부모 : 현재 agent / MON 객체 생성
		a_mon = adder_mon::type_id::create("MON", this);
		// driver 생성 => 이름 : DRV, 부모 : 현재 agent / DRV 객체 생성
		a_drv = adder_drv::type_id::create("DRV", this);
		// sequencer 생성 => 이름 : SQR, 부모 : 현재 agent / SQR 객체 생성
		a_sqr = uvm_sequencer#(adder_seq_item)::type_id::create("SQR", this);
		endfunction

	// connect phase : 컴포넌트끼리 연결하는 단계
	// sequencer 안에는 데이터를 보내는 "seq_item_export"가 있음
	// driver 안에는 데이터를 받는 "seq_item_import"가 있음
	// connect()를 통해 연결
	virtual function void connect_phase(uvm_phase phase);
		// 부모 connect_phase 실행
		super.connect_phase(phase);
		// driver와 sequencer 연결
		// driver가 transaction을 받을 수 있도록 연결
		// driver <- sequencer
		a_drv.seq_item_port.connect(a_sqr.seq_item_export);			;
	endfunction
endclass

// environment : agent,scoreboard 관리
// environment 클래스 선언
// uvm_env를 상속받음
class adder_env extends uvm_env;
	// 팩토리 등록
	`uvm_component_utils(adder_env)

	// agent 핸들 선언
	// driver, monitor, sequencer를 포함
	adder_agent a_agt;
	// scoreboard 핸들 선언
	adder_scb a_scb;

	// 생성자
	function new(string name = "adde_env", uvm_component c);
		// 부모 생성자 호출
		super.new(name, c);
	endfunction

	// build phase : 컴포넌트 생성 단계
	virtual function void build_phase(uvm_phase phase);
		// 부모 build_phase 실행
		super.build_phase(phase);
		// agent 생성, env 아래에 생성됨
		a_agt = adder_agent::type_id::create("AGT", this); // make instance
		// scoreboard 생성, env 아래에 생성됨
		a_scb = adder_scb::type_id::create("SCB", this); // make instance
		endfunction

	// connect phase : 컴포넌트끼리 연결하는 단계
	// monitor 안에 데이터를 보내는 "uvm_analysis_port#(adder_seq_item) send"가 있음
	// scoreboard 안에 데이터를 받는 "uvm_analysis_imp#(adder_seq_item, adder_scb) recv"가 있음
	virtual function void connect_phase(uvm_phase phase);
		// 부모 connect_phase 실행
		super.connect_phase(phase);
		// monitor의 analysis port와 scoreboard의 analysis import 연결
		a_agt.a_mon.send.connect(a_scb.recv);			;
	endfunction
endclass

// test 클래스 선언
// uvm_test를 상속 받음
class adder_test extends uvm_test;
	// 팩토리 등록
	// run_test("adder_test")가 실행될 때 팩토리가 이 클래스를 생성할 수 있게 등록
	`uvm_component_utils(adder_test) // factory에 adder_test 등록 macro
	
	// sequence 핸들 선언, 랜덤 데이터를 생성할 객체
	adder_seq a_seq;
	// environment 핸들 선언, agent와 scoreboard를 포함
	adder_env a_env; // handler 만들기

	// 생성자
	function new(string name = "adder_test", uvm_component c);
		// 부모 생성자 호출
		super.new(name, c);
	endfunction

	// build_phase : 객체 생성단계
	virtual function void build_phase(uvm_phase phase);
		// 부모 build_phase 실행
		super.build_phase(phase);
		// sequence 생성
		a_seq = adder_seq::type_id::create("SEQ", this); // make instance
		// environment 생성 TEST
 		//                  └─ ENV
		a_env = adder_env::type_id::create("ENV", this); // make instance
	endfunction

	// run phase : 실제 테스트 수행
	virtual task run_phase(uvm_phase phase);
		// 시뮬레이션 종료 방지
		// objection이 올라가 있는 동안 UVM은 테스트가 끝나지 않았다고 판단
		phase.raise_objection(this);
		// sequence 시작 sequencer 위에서 sequence 실행
		// a_env, a_agt, a_sqr을 찾아감
		// environment안의 agent 안의 sequencer를 찾음
		// 그리고 sequence의 boby가 실행됨
		a_seq.start(a_env.a_agt.a_sqr); // env 안에 agt 안에 seq를 연결
		// sequence 종료 후 objection 제거
		phase.drop_objection(this);
	endtask
endclass

// 최상위 테스트벤치 모듈
// 시뮬레이션은 여기서 시작됨
module tb_adder ();

	// 인터페이스 인스턴스 생성
	// interface 안에 선언된
	// a, b, y 신호가 실제로 생성됨
	adder_intf adder_if(); // 진짜 신호선 생성

	// DUT(Device Under Test) 생성
	// DUT 포트와 interface 신호 연결
	adder dut(
		// DUT의 입력 a ← interface의 a
		.a(adder_if.a),
		// DUT의 입력 b ← interface의 b
		.b(adder_if.b),
		// DUT의 출력 y → interface의 y
		.y(adder_if.y)
	);

	// 파형 저장 설정
	// 시뮬레이션 시작 시 1번 실행
	initial begin
		// 현재 모듈(tb_adder) 아래의
		// 모든 신호를 FSDB에 저장
		$fsdbDumpvars(0);
		// 생성될 파형 파일 이름 지정
		$fsdbDumpfile("wave.fsdb");
	end

	// UVM 시작
	// 시뮬레이션 시작 시 1번 실행
	initial begin
		// 실제 interface(adder_if)를
		// UVM Config DB에 등록
		// Driver와 Monitor는
		// 여기 등록된 interface를
		// build_phase에서 get()으로 가져감
		// null      : 최상위부터 등록
		// "*"       : 모든 UVM 컴포넌트에서 접근 가능
		// "adder_if": 저장 이름(Key)
		// adder_if  : 실제 interface 객체
		uvm_config_db#(virtual adder_intf)::set(null, "*", "adder_if", adder_if);
		// UVM 시작
		// Factory가 adder_test 생성
		// 이후 자동으로
		// build_phase
		// connect_phase
		// run_phase
		// report_phase
		// 순서로 실행됨
		run_test("adder_test");
	end

endmodule
