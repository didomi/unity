using System;
using System.Collections.Generic;
using UnityEngine;

namespace IO.Didomi.SDK.Android
{
    /// <summary>
    /// Manual consent UI mode (<c>handleConsentUIAutomatically = false</c>) on Android.
    /// Keeps the consent UI view received in the <c>consentUIReady</c> event (a <c>DidomiConsentWebView</c>, handled as a
    /// <c>android.webkit.WebView</c>: the class is obfuscated in the Android SDK 2.56.0, so it is never referenced by name
    /// and its <c>cleanup()</c> / <c>handleBackNavigation()</c> methods are called by name, with fallbacks),
    /// displays it full screen in the current Activity when <c>ShowConsentUI()</c> is called,
    /// and removes / releases it when the <c>consentUIFinished</c> event is received.
    /// All the state is read and changed on the Android UI thread.
    /// </summary>
    internal static class AndroidConsentUIHandler
    {
        private const string UnityPlayerFullClassName = "com.unity3d.player.UnityPlayer";
        private const string WebViewClassName = "android.webkit.WebView";
        private const string ComponentActivityClassName = "androidx.activity.ComponentActivity";
        // android.R.id.content
        private const int AndroidContentViewId = 0x01020002;
        // ViewGroup.LayoutParams.MATCH_PARENT
        private const int MatchParent = -1;
        // KeyEvent.KEYCODE_BACK
        private const int KeyCodeBack = 4;
        // KeyEvent.ACTION_UP
        private const int KeyActionUp = 1;

        // Consent UI received in the last consentUIReady event, kept until the matching consentUIFinished event
        private static AndroidJavaObject pendingView;
        // Consent UI views currently displayed by the plugin (the last one is on top)
        private static readonly List<AndroidJavaObject> displayedViews = new List<AndroidJavaObject>();
        // OnBackPressedCallback registered while a consent UI is displayed (ComponentActivity only)
        private static AndroidJavaObject backPressedCallback;

        /// <summary>
        /// Keep the consent UI to display it on <c>ShowConsentUI()</c>.
        /// If a consent UI displayed by the plugin is still visible, the new one is displayed right away.
        /// </summary>
        public static void OnConsentUIReady(AndroidJavaObject view)
        {
            if (view == null)
            {
                Debug.Log("Didomi - ConsentUIReady event received without a view");
                return;
            }

            RunOnUiThread(activity =>
            {
                // The event is received by each registered listener
                if (IsSameObject(pendingView, view) || FindDisplayedView(view) >= 0)
                {
                    view.Dispose();
                    return;
                }

                // The previous pending view is still referenced if it is displayed
                if (pendingView != null && FindDisplayedView(pendingView) < 0)
                {
                    pendingView.Dispose();
                }
                pendingView = view;

                if (displayedViews.Count > 0)
                {
                    Display(activity, view);
                }
            });
        }

        /// <summary>
        /// Remove the consent UI displayed by the plugin and release it.
        /// </summary>
        public static void OnConsentUIFinished(AndroidJavaObject view)
        {
            RunOnUiThread(activity =>
            {
                if (view == null)
                {
                    // No view in the event: release everything the plugin holds
                    foreach (var displayedView in displayedViews.ToArray())
                    {
                        Release(displayedView);
                    }
                    if (pendingView != null)
                    {
                        Release(pendingView);
                    }
                    return;
                }

                var index = FindDisplayedView(view);
                if (index >= 0)
                {
                    Release(displayedViews[index]);
                }
                else if (IsSameObject(pendingView, view))
                {
                    Release(pendingView);
                }
                else
                {
                    // Not (or no longer) held by the plugin: cleanup() can be called more than once
                    CleanupConsentWebView(view);
                }

                view.Dispose();
            });
        }

        /// <summary>
        /// Display the pending consent UI full screen in the current Activity.
        /// </summary>
        public static void ShowConsentUI()
        {
            RunOnUiThread(activity =>
            {
                if (pendingView == null)
                {
                    Debug.Log("Didomi - ShowConsentUI: no consent UI to display (wait for the ConsentUIReady event)");
                    return;
                }

                if (FindDisplayedView(pendingView) >= 0)
                {
                    Debug.Log("Didomi - ShowConsentUI: the consent UI is already displayed");
                    return;
                }

                Display(activity, pendingView);
            });
        }

        private static void Display(AndroidJavaObject activity, AndroidJavaObject view)
        {
            if (activity == null)
            {
                Debug.Log("Didomi - Unable to display the consent UI: no current Activity");
                return;
            }

            using (var parent = view.Call<AndroidJavaObject>("getParent"))
            {
                if (parent != null)
                {
                    Debug.Log("Didomi - Unable to display the consent UI: it is already attached to a view");
                    return;
                }
            }

            using (var content = activity.Call<AndroidJavaObject>("findViewById", AndroidContentViewId))
            {
                if (content == null)
                {
                    Debug.Log("Didomi - Unable to display the consent UI: the Activity has no content view");
                    return;
                }

                using (var layoutParams = new AndroidJavaObject("android.widget.FrameLayout$LayoutParams", MatchParent, MatchParent))
                {
                    content.Call("addView", view, layoutParams);
                }
            }

            displayedViews.Add(view);

            // Back key: the focused consent UI receives the key event before the Activity
            view.Call("setOnKeyListener", new BackKeyListenerProxy());
            view.Call<bool>("requestFocus");
            RegisterBackPressedCallback(activity);
        }

        /// <summary>
        /// Remove the view if the plugin displayed it, release it and forget it.
        /// </summary>
        private static void Release(AndroidJavaObject view)
        {
            var index = FindDisplayedView(view);
            var isPending = IsSameObject(pendingView, view);

            if (index >= 0)
            {
                RemoveFromParent(displayedViews[index]);
            }

            CleanupConsentWebView(view);

            if (index >= 0)
            {
                var displayedView = displayedViews[index];
                displayedViews.RemoveAt(index);
                if (!isPending)
                {
                    displayedView.Dispose();
                }
            }

            if (isPending)
            {
                pendingView.Dispose();
                pendingView = null;
            }

            if (displayedViews.Count == 0)
            {
                UnregisterBackPressedCallback();
            }
        }

        private static void RemoveFromParent(AndroidJavaObject view)
        {
            try
            {
                using (var parent = view.Call<AndroidJavaObject>("getParent"))
                {
                    parent?.Call("removeView", view);
                }
            }
            catch (Exception ex)
            {
                Debug.Log(string.Format("Didomi - Unable to remove the consent UI: {0}", ex));
            }
        }

        /// <summary>
        /// Release the consent UI with <c>DidomiConsentWebView.cleanup()</c> (it can be called more than once).
        /// Fallback if the method cannot be found: remove the view from its parent and destroy the WebView.
        /// </summary>
        private static void CleanupConsentWebView(AndroidJavaObject view)
        {
            // TODO: call cleanup() without fallback once the Android SDK keeps DidomiConsentWebView (CMP-7452)
            try
            {
                view.Call("cleanup");
                return;
            }
            catch (Exception ex)
            {
                Debug.Log(string.Format("Didomi - cleanup() not available on the consent UI, destroying it: {0}", ex.Message));
            }

            RemoveFromParent(view);
            if (IsInstanceOf(view, WebViewClassName))
            {
                try
                {
                    view.Call("destroy");
                }
                catch (Exception ex)
                {
                    Debug.Log(string.Format("Didomi - Unable to destroy the consent UI: {0}", ex.Message));
                }
            }
        }

        private static void HandleBackNavigation()
        {
            if (displayedViews.Count == 0)
            {
                return;
            }

            // If handleBackNavigation() cannot be found, the Back press is still consumed:
            // the consent UI cannot be dismissed with the Back button
            var view = displayedViews[displayedViews.Count - 1];
            // TODO: call handleBackNavigation() without fallback once the Android SDK keeps DidomiConsentWebView (CMP-7452)
            try
            {
                view.Call<bool>("handleBackNavigation");
            }
            catch (Exception ex)
            {
                Debug.Log(string.Format("Didomi - handleBackNavigation() not available on the consent UI: {0}", ex.Message));
            }
        }

        /// <summary>
        /// Intercept the Back press with an OnBackPressedDispatcher callback if the Activity is a ComponentActivity
        /// (best effort: OnBackPressedCallback is an abstract class, the callback is created with the Kotlin
        /// <c>OnBackPressedDispatcher.addCallback</c> extension). The key listener set on the view handles the other cases.
        /// </summary>
        private static void RegisterBackPressedCallback(AndroidJavaObject activity)
        {
            if (backPressedCallback != null || !IsInstanceOf(activity, ComponentActivityClassName))
            {
                return;
            }

            try
            {
                using (var dispatcher = activity.Call<AndroidJavaObject>("getOnBackPressedDispatcher"))
                using (var extensions = new AndroidJavaClass("androidx.activity.OnBackPressedDispatcherKt"))
                {
                    backPressedCallback = extensions.CallStatic<AndroidJavaObject>(
                        "addCallback", dispatcher, activity, true, new BackPressedFunctionProxy());
                }
            }
            catch (Exception ex)
            {
                Debug.Log(string.Format("Didomi - Unable to register the Back press callback: {0}", ex.Message));
            }
        }

        private static void UnregisterBackPressedCallback()
        {
            if (backPressedCallback == null)
            {
                return;
            }

            try
            {
                backPressedCallback.Call("remove");
            }
            catch (Exception ex)
            {
                Debug.Log(string.Format("Didomi - Unable to remove the Back press callback: {0}", ex.Message));
            }
            backPressedCallback.Dispose();
            backPressedCallback = null;
        }

        private static int FindDisplayedView(AndroidJavaObject view)
        {
            return displayedViews.FindIndex(displayedView => IsSameObject(displayedView, view));
        }

        private static bool IsSameObject(AndroidJavaObject first, AndroidJavaObject second)
        {
            if (first == null || second == null)
            {
                return false;
            }

            return AndroidJNI.IsSameObject(first.GetRawObject(), second.GetRawObject());
        }

        private static bool IsInstanceOf(AndroidJavaObject obj, string className)
        {
            if (obj == null)
            {
                return false;
            }

            try
            {
                using (var javaClass = new AndroidJavaClass(className))
                {
                    return AndroidJNI.IsInstanceOf(obj.GetRawObject(), javaClass.GetRawClass());
                }
            }
            catch (Exception)
            {
                // Class not available in the app
                return false;
            }
        }

        /// <summary>
        /// Run the action on the Android UI thread (right away if already on it) with the current Activity.
        /// </summary>
        private static void RunOnUiThread(Action<AndroidJavaObject> action)
        {
            try
            {
                using (var playerClass = new AndroidJavaClass(UnityPlayerFullClassName))
                using (var activity = playerClass.GetStatic<AndroidJavaObject>("currentActivity"))
                {
                    if (activity == null)
                    {
                        Debug.Log("Didomi - No current Activity to handle the consent UI");
                        return;
                    }

                    activity.Call("runOnUiThread", new AndroidJavaRunnable(() =>
                    {
                        try
                        {
                            using (var currentPlayerClass = new AndroidJavaClass(UnityPlayerFullClassName))
                            using (var currentActivity = currentPlayerClass.GetStatic<AndroidJavaObject>("currentActivity"))
                            {
                                action(currentActivity);
                            }
                        }
                        catch (Exception ex)
                        {
                            Debug.LogError(string.Format("Didomi - Error while handling the consent UI: {0}", ex));
                        }
                    }));
                }
            }
            catch (Exception ex)
            {
                Debug.LogError(string.Format("Didomi - Error while handling the consent UI: {0}", ex));
            }
        }

        /// <summary>
        /// <c>android.view.View.OnKeyListener</c> set on the displayed consent UI to handle the Back key.
        /// </summary>
        private class BackKeyListenerProxy : AndroidJavaProxy
        {
            public BackKeyListenerProxy() : base("android.view.View$OnKeyListener") { }

            public bool onKey(AndroidJavaObject view, int keyCode, AndroidJavaObject keyEvent)
            {
                if (keyCode != KeyCodeBack)
                {
                    return false;
                }

                if (keyEvent != null && keyEvent.Call<int>("getAction") == KeyActionUp)
                {
                    HandleBackNavigation();
                }

                // Consume both the down and up events so the Activity does not handle the Back press
                return true;
            }
        }

        /// <summary>
        /// <c>kotlin.jvm.functions.Function1</c> called by the OnBackPressedCallback created with
        /// <c>OnBackPressedDispatcher.addCallback</c>.
        /// </summary>
        private class BackPressedFunctionProxy : AndroidJavaProxy
        {
            public BackPressedFunctionProxy() : base("kotlin.jvm.functions.Function1") { }

            public AndroidJavaObject invoke(AndroidJavaObject callback)
            {
                HandleBackNavigation();
                return null;
            }
        }
    }
}
