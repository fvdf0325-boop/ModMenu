using System.Runtime.InteropServices;
using UnityEngine;

/// <summary>
/// ModMenuFramework.framework 를 유니티에서 호출하는 브릿지
/// 사용법: ModMenuBridge 스크립트를 씬의 빈 오브젝트에 붙이세요
/// </summary>
public class ModMenuBridge : MonoBehaviour
{
#if UNITY_IOS && !UNITY_EDITOR
    [DllImport("__Internal")]
    private static extern void _ShowModMenu();

    [DllImport("__Internal")]
    private static extern void _HideModMenu();
#endif

    void Awake()
    {
        DontDestroyOnLoad(gameObject);
    }

    void Update()
    {
        // 3손가락 탭으로 메뉴 열기
        if (Input.touchCount == 3 && Input.GetTouch(0).phase == TouchPhase.Began)
        {
            Show();
        }
    }

    public static void Show()
    {
#if UNITY_IOS && !UNITY_EDITOR
        _ShowModMenu();
#else
        Debug.Log("[ModMenu] Show() called (Editor mode - no UI)");
#endif
    }

    public static void Hide()
    {
#if UNITY_IOS && !UNITY_EDITOR
        _HideModMenu();
#else
        Debug.Log("[ModMenu] Hide() called (Editor mode - no UI)");
#endif
    }
}
