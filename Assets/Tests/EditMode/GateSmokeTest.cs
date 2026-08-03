using NUnit.Framework;

/// <summary>
/// 게이트 배선 확인용 최소 테스트. (CLAUDE.md 제4원칙 — 게이트 통과만이 완료)
/// 이 테스트가 배치모드에서 통과하면 tools/gate.ps1 의 게이트 1이 실제로 동작한다는 뜻이다.
/// 게임 로직 테스트는 여기 두지 말고 기능별 파일로 분리할 것.
/// </summary>
public class GateSmokeTest
{
    [Test]
    public void TestRunnerIsWired()
    {
        Assert.IsTrue(true, "EditMode 테스트 러너가 살아 있다.");
    }
}
