using System.Collections;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.TestTools;
using IO.Didomi.SDK;
using IO.Didomi.SDK.Events;

/// <summary>
/// Tests related to SDK initialization parameters
/// </summary>
public class InitializeParametersTestsSuite: DidomiBaseTests
{
    
    private string noticeId = "XWhEXzb9";
    private bool consentUIReadyEvent = false;
    private bool consentUIFinishedEvent = false;

    [OneTimeSetUp]
    protected void SetUpSuite()
    {
        eventListener.ConsentUIReady += EventListener_ConsentUIReady;
        eventListener.ConsentUIFinished += EventListener_ConsentUIFinished;
    }

    [OneTimeTearDown]
    protected void TearDownSuite()
    {
        eventListener.ConsentUIReady -= EventListener_ConsentUIReady;
        eventListener.ConsentUIFinished -= EventListener_ConsentUIFinished;
    }

    [SetUp]
    public new void Setup()
    {
        base.Setup();
    }

    [TearDown]
    public new void TearDown()
    {
        base.TearDown();
        Didomi.GetInstance().Reset();
        consentUIReadyEvent = false;
        consentUIFinishedEvent = false;
    }

    [UnityTest]
    public IEnumerator TestWithCountryFR()
    {
        yield return LoadSdk(noticeId: noticeId, countryCode: "FR");

        Assert.AreEqual("gdpr", Didomi.GetInstance().GetCurrentUserStatus().Regulation);
    }

    [UnityTest]
    public IEnumerator TestWithCountryUSRegionCA()
    {
        yield return LoadSdk(noticeId: noticeId, countryCode: "US", regionCode: "CA");

        Assert.AreEqual("cpra", Didomi.GetInstance().GetCurrentUserStatus().Regulation);
    }

    [UnityTest]
    public IEnumerator TestWithCountryAU()
    {
        yield return LoadSdk(noticeId: noticeId, countryCode: "AU");

        Assert.AreEqual("none", Didomi.GetInstance().GetCurrentUserStatus().Regulation);
    }

    [UnityTest]
    public IEnumerator TestWithIsUnderage()
    {
        yield return LoadSdk(noticeId: noticeId, isUnderage: true);

        Assert.IsTrue(Didomi.GetInstance().IsReady());
    }

    [Test]
    public void TestHandleConsentUIAutomaticallyParameter()
    {
        Assert.IsTrue(new DidomiInitializeParameters("apiKey").handleConsentUIAutomatically);
        Assert.IsFalse(new DidomiInitializeParameters("apiKey", handleConsentUIAutomatically: false).handleConsentUIAutomatically);
    }

    [UnityTest]
    public IEnumerator TestWithManualConsentUI()
    {
        // Default notice (the one displayed in UITestsSuite)
        yield return LoadSdk(handleConsentUIAutomatically: false);

        Assert.IsTrue(Didomi.GetInstance().IsReady());

        // No consent UI to display yet: nothing happens
        Didomi.GetInstance().ShowConsentUI();
        yield return new WaitForSeconds(1);
        Assert.IsFalse(consentUIReadyEvent, "ConsentUIReady event should not be triggered");
        Assert.IsFalse(Didomi.GetInstance().IsNoticeVisible(), "Notice should not be visible");

#if UNITY_IOS && !UNITY_EDITOR
        // On iOS, the manual mode also works with the native UI (on Android, it requires the Web SDK UI)
        Didomi.GetInstance().SetupUI();
        yield return new WaitForSeconds(1);
        Assert.IsTrue(consentUIReadyEvent, "ConsentUIReady event should be triggered");

        Didomi.GetInstance().ShowConsentUI();
        yield return new WaitForSeconds(1);

        Didomi.GetInstance().HideNotice();
        yield return new WaitForSeconds(1);
        Assert.IsTrue(consentUIFinishedEvent, "ConsentUIFinished event should be triggered");
#else
        Assert.IsFalse(consentUIFinishedEvent, "ConsentUIFinished event should not be triggered");
#endif
    }

    private void EventListener_ConsentUIReady(object sender, ConsentUIReadyEvent e)
    {
        consentUIReadyEvent = true;
    }

    private void EventListener_ConsentUIFinished(object sender, ConsentUIFinishedEvent e)
    {
        consentUIFinishedEvent = true;
    }
}
