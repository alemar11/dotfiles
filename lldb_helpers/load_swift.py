"""LLDB commands for Swift expressions and UIKit or AppKit inspection."""

from pathlib import Path
import shlex

import lldb


# LLDB reports this error for successful expressions without a return value.
_NO_RESULT = 0x1001


def _paused(ctx, result):
    if not ctx.frame.IsValid() or ctx.process.GetState() != lldb.eStateStopped:
        result.SetError("Pause the process and select a stack frame first.")
        return False
    return True


def _evaluate(ctx, result, source, language):
    if not _paused(ctx, result):
        return None

    options = lldb.SBExpressionOptions()
    options.SetLanguage(language)
    value = ctx.frame.EvaluateExpression(source, options)
    error = value.GetError()
    if error.Fail() and error.GetError() != _NO_RESULT:
        result.SetError(str(error))
        return None
    return value


def _swift(ctx, result, path, suffix=""):
    try:
        source = path.read_text(encoding="utf-8")
    except (OSError, UnicodeError) as error:
        result.SetError(str(error))
        return None
    return _evaluate(ctx, result, source + "\n" + suffix, lldb.eLanguageTypeSwift)


@lldb.command("load_swift")
def load_swift(debugger, command, ctx, result, _):
    """Load a Swift source file into the selected frame."""
    try:
        args = shlex.split(command)
        if len(args) != 1:
            raise ValueError("Usage: load_swift <path>")
        path = Path(args[0]).expanduser()
    except (ValueError, RuntimeError) as error:
        result.SetError(str(error))
        return
    if _swift(ctx, result, path) is not None:
        result.AppendMessage(f"Loaded {path.name}")


def _framework(ctx, result):
    if not _paused(ctx, result):
        return None

    # Catalyst may load both frameworks. Prefer UIKit for its iOS ABI.
    modules = {module.file.basename for module in ctx.target.modules}
    if "-macos" in ctx.target.triple:
        return "appkit" if "AppKit" in modules else ""
    if modules.intersection({"UIKit", "UIKitCore"}):
        return "uikit"
    return ""


@lldb.command("lh")
def load_helpers(debugger, command, ctx, result, _):
    """Load $json and the current process's UI helpers at a main-thread breakpoint."""
    if command.strip():
        result.SetError("Usage: lh")
        return
    framework = _framework(ctx, result)
    if framework is None:
        return
    files = ["json.swift"]
    if framework:
        files.append(framework + ".swift")
    for name in files:
        if _swift(ctx, result, Path(__file__).with_name(name)) is None:
            return
        result.AppendMessage(f"Loaded {name}")


@lldb.command("json")
def pretty_json(debugger, command, ctx, result, _):
    """Pretty-print Swift Data or a JSON-compatible value without requiring lh."""
    if not command.strip():
        result.SetError("Usage: json <Swift expression>")
        return
    value = _swift(ctx, result, Path(__file__).with_name("json.swift"), f"$json({command})")
    if value is not None:
        result.AppendMessage(value.GetObjectDescription() or "No JSON output")


def _hierarchy(ctx, result, command, *, constraints):
    if command.strip():
        result.SetError("This command takes no arguments.")
        return
    framework = _framework(ctx, result)
    if framework is None:
        return
    if not framework:
        result.SetError("The process has no UIKit or AppKit views.")
        return
    if framework == "appkit":
        flag = "true" if constraints else "false"
        value = _swift(ctx, result, Path(__file__).with_name("appkit_trace.swift"),
                       f"$appKitTrace(constraints: {flag})")
        if value is not None:
            result.AppendMessage(value.GetObjectDescription() or "No AppKit output")
        return

    # Both selectors are private UIKit debugging methods and may disappear.
    selector = "_autolayoutTrace" if constraints else "_printHierarchy"
    receiver = "window" if constraints else "window.rootViewController"
    source = """
    @import UIKit;
    UIWindow *window = nil;
    int count = 0;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState != UISceneActivationStateForegroundActive ||
            ![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *candidate in ((UIWindowScene *)scene).windows) {
            if (candidate.isKeyWindow) { window = candidate; count++; }
        }
    }
    id receiver = count == 1 ? RECEIVER : nil;
    SEL selector = NSSelectorFromString(@"SELECTOR");
    (id)((BOOL)[receiver respondsToSelector:selector] ? (id)[receiver performSelector:selector] : nil)
    """
    source = source.replace("RECEIVER", receiver).replace("SELECTOR", selector)
    value = _evaluate(ctx, result, source, lldb.eLanguageTypeObjC_plus_plus)
    if value is not None:
        description = value.GetObjectDescription()
        if description:
            result.AppendMessage(description)
        else:
            result.SetError(f"Expected one active key window supporting {selector}.")


@lldb.command("vh")
def view_hierarchy(debugger, command, ctx, result, _):
    """Print the active window's view or controller hierarchy."""
    _hierarchy(ctx, result, command, constraints=False)


@lldb.command("al")
def autolayout(debugger, command, ctx, result, _):
    """Print the active window's Auto Layout trace."""
    _hierarchy(ctx, result, command, constraints=True)
