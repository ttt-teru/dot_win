;*****************************************************************************
; IME制御用 関数群 (IME.ahk)
;
; AutoHotkey: v2
; Language: Japanese
; Platform: Windows NT系
;
; 元ライブラリ:
; Author: eamat.
;
; AutoHotkey v2 移植版
;*****************************************************************************
#Requires AutoHotkey v2.0

;-----------------------------------------------------------
; IME制御対象の HWND を取得
;
; WinTitle="A" : 対象Window
;
; アクティブWindowの場合:
;   GUIThreadInfoからフォーカス中のControlを取得
;
; 非アクティブWindowの場合:
;   WindowのHWNDを使用
;-----------------------------------------------------------
IME_GetHwnd(WinTitle := "A")
{
    hwnd := WinGetID(WinTitle)

    if !hwnd
        return 0

    ; アクティブWindowの場合はフォーカス中のControlを取得
    if WinActive(WinTitle)
    {
        ptrSize := A_PtrSize
        cbSize := 4 + 4 + (ptrSize * 6) + 16

        stGTI := Buffer(cbSize, 0)

        NumPut("UInt", cbSize, stGTI, 0)

        ; 対象WindowのスレッドIDを取得
        threadId := DllCall(
            "GetWindowThreadProcessId",
            "Ptr", hwnd,
            "Ptr", 0,
            "UInt"
        )

        if threadId
        {
            if DllCall(
                "GetGUIThreadInfo",
                "UInt", threadId,
                "Ptr", stGTI,
                "Int"
            )
            {
                ; hwndFocusの取得
                focusHwnd := NumGet(
                    stGTI,
                    8 + ptrSize,
                    "Ptr"
                )

                if focusHwnd
                    hwnd := focusHwnd
            }
        }
    }

    return hwnd
}

;-----------------------------------------------------------
; IME制御メッセージ送信
;
; wParam : IME_CONTROLの制御コード
; lParam : 制御値
;-----------------------------------------------------------
IME_SendControl(WinTitle, wParam, lParam := 0)
{
    hwnd := IME_GetHwnd(WinTitle)

    if !hwnd
        return 0

    imeHwnd := DllCall(
        "imm32\ImmGetDefaultIMEWnd",
        "Ptr", hwnd,
        "Ptr"
    )

    if !imeHwnd
        return 0

    return DllCall(
        "SendMessage",
        "Ptr", imeHwnd,
        "UInt", 0x0283,     ; WM_IME_CONTROL
        "UPtr", wParam,
        "Ptr", lParam,
        "Ptr"
    )
}

;-----------------------------------------------------------
; IMEの状態取得
;
; WinTitle="A" : 対象Window
;
; 戻り値:
;   1 : ON
;   0 : OFF
;-----------------------------------------------------------
IME_GET(WinTitle := "A")
{
    return IME_SendControl(
        WinTitle,
        0x0005     ; IMC_GETOPENSTATUS
    )
}

;-----------------------------------------------------------
; IMEの状態設定
;
; SetSts:
;   1 : ON
;   0 : OFF
;
; WinTitle="A" : 対象Window
;-----------------------------------------------------------
IME_SET(SetSts, WinTitle := "A")
{
    return IME_SendControl(
        WinTitle,
        0x0006,    ; IMC_SETOPENSTATUS
        SetSts
    )
}

;===========================================================================
; IME 入力モード
;
; DEC  HEX   入力モード
;   0  0x00  半英数
;   3  0x03  半角カタカナ
;   8  0x08  全角英数
;   9  0x09  ひらがな
;  11  0x0B  全角カタカナ
;  16  0x10  ローマ字半英数
;  19  0x13  半角カタカナ
;  24  0x18  全角英数
;  25  0x19  ひらがな
;  27  0x1B  全角カタカナ
;===========================================================================

;-----------------------------------------------------------
; IME入力モード取得
;
; 戻り値: 入力モード
;-----------------------------------------------------------
IME_GetConvMode(WinTitle := "A")
{
    return IME_SendControl(
        WinTitle,
        0x0001     ; IMC_GETCONVERSIONMODE
    )
}

;-----------------------------------------------------------
; IME入力モード設定
;
; ConvMode: 入力モード
;-----------------------------------------------------------
IME_SetConvMode(ConvMode, WinTitle := "A")
{
    return IME_SendControl(
        WinTitle,
        0x0002,    ; IMC_SETCONVERSIONMODE
        ConvMode
    )
}

;===========================================================================
; IME 変換モード
;
; MS-IME:
;   0 : 無変換
;   1 : 人名/地名
;   8 : 一般
;  16 : 話し言葉
;
; ATOK:
;   0 : 固定
;   1 : 複合語
;   4 : 自動
;   8 : 連文節
;===========================================================================

;-----------------------------------------------------------
; IME変換モード取得
;-----------------------------------------------------------
IME_GetSentenceMode(WinTitle := "A")
{
    return IME_SendControl(
        WinTitle,
        0x0003     ; IMC_GETSENTENCEMODE
    )
}

;-----------------------------------------------------------
; IME変換モード設定
;-----------------------------------------------------------
IME_SetSentenceMode(SentenceMode, WinTitle := "A")
{
    return IME_SendControl(
        WinTitle,
        0x0004,    ; IMC_SETSENTENCEMODE
        SentenceMode
    )
}

;===========================================================================
; IME 文字入力状態取得
;
; 標準対応IME:
;   ATOK系
;   MS-IME
;   WXG
;   SKKIME
;   Google日本語入力
;
; WinTitle="A" : 対象Window
; ConvCls=""   : 入力窓のクラス名（正規表現）
; CandCls=""   : 候補窓のクラス名（正規表現）
;
; 戻り値:
;   0 : その他の状態
;   1 : 文字入力中または変換中
;   2 : 変換候補窓が表示中
;===========================================================================
IME_GetConverting(WinTitle := "A", ConvCls := "", CandCls := "")
{
    ; 入力窓のクラス名
    ConvCls .= (ConvCls ? "|" : "")
        . "ATOK\d+CompStr"
        . "|imejpstcnv\d+"
        . "|WXGIMEConv"
        . "|SKKIME\d+\.*\d+UCompStr"
        . "|MSCTFIME Composition"

    ; 変換候補窓のクラス名
    CandCls .= (CandCls ? "|" : "")
        . "ATOK\d+Cand"
        . "|imejpstCandList\d+|imejpstcand\d+"
        . "|mscandui\d+\.candidate"
        . "|WXGIMECand"
        . "|SKKIME\d+\.*\d+UCand"

    ; Google日本語入力
    CandGCls := "GoogleJapaneseInputCandidateWindow"

    hwnd := IME_GetHwnd(WinTitle)

    if !hwnd
        return 0

    pid := WinGetPID("ahk_id " hwnd)

    ; 現在のタイトル照合モードを保存
    oldMode := A_TitleMatchMode

    try
    {
        SetTitleMatchMode("RegEx")

        ; 変換候補窓
        if WinExist("ahk_class " CandCls " ahk_pid " pid)
            return 2

        ; Google日本語入力の候補窓
        if WinExist("ahk_class " CandGCls)
            return 2

        ; 入力・変換中のウィンドウ
        if WinExist("ahk_class " ConvCls " ahk_pid " pid)
            return 1

        return 0
    }
    finally
    {
        ; タイトル照合モードを元に戻す
        SetTitleMatchMode(oldMode)
    }
}
