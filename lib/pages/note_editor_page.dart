import 'dart:math';

import 'package:appdev_project/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../databases/database.dart';
import '../services/note_editor.dart';
import '../services/ui_builder.dart';
import '../themes/colors.dart';

class NoteEditorPage extends StatefulWidget {
  //  requird to pass note
  //  kasi note editor duh
  final String noteId;
  final UserSettings userSettings;
  const NoteEditorPage({
    super.key,
    required this.noteId,
    required this.userSettings,
  });

  @override
  State<NoteEditorPage> createState() => _NoteEditorPage();
}

//  note: i used StreamBuilder to always show
//    an updated version of title and content list

class _NoteEditorPage extends State<NoteEditorPage> {
  //  controller for title
  final NoteEditor editor = NoteEditor();
  final TextEditingController titleController = TextEditingController();
  String? noteTitle;

  //  controllers for note input
  final TextEditingController topicController = TextEditingController();
  final TextEditingController infoController = TextEditingController();

  //  focus nodes: control which textfield has the cursor thing
  FocusNode topicFocus = FocusNode();
  FocusNode infoFocus = FocusNode();

  void saveTopic(value, id) async {
    //  SAVE PROGRESS to firestore
    await editor.updateContentRow(
      this,
      noteId: widget.noteId,
      contentId: id,
      topic: value,
      information: infoController.text,
    );
  }

  void saveInfo(value, id) async {
    //  SAVE PROGRESS to firestore
    await editor.updateContentRow(
      this,
      noteId: widget.noteId,
      contentId: id,
      topic: topicController.text,
      information: value,
    );
  }

  //  flag for creating initial row upon note creation
  bool hasCreatedInitialRow = false;

  //  store id of row being typed in
  String? activeRowId;

  List<ContentItem>? currrows;
  int? currindex;

  //  dispose
  @override
  void dispose() {
    titleController.dispose();
    topicController.dispose();
    infoController.dispose();
    topicFocus.dispose();
    infoFocus.dispose();
    super.dispose();
  }

  //  method for switching to a new topic-info  row
  Future<void> selectRowForEdit(ContentItem item) async {
    //  SAVE this row if another row was already open
    // (it wasn't the one being selected)
    if (activeRowId != null && activeRowId != item.id) {
      await editor.updateContentRow(
        this,
        noteId: widget.noteId,
        contentId: activeRowId!,
        topic: topicController.text,
        information: infoController.text,
      );
    }

    //  by selecting a row,
    //  update controller values
    //  + mark this row as the active one
    setState(() {
      activeRowId = item.id;
      currindex = item.position;
      topicController.text = item.topic;
      infoController.text = item.information;
    });
  }

  //  method for saving currently active row
  Future<void> saveActiveRow() async {
    //  stop if no active roww to begin with
    if (activeRowId == null) return;

    await editor.updateContentRow(
      this,
      noteId: widget.noteId,
      contentId: activeRowId!,
      topic: topicController.text,
      information: infoController.text,
    );

    setState(() {
      activeRowId = null;
      topicController.clear();
      infoController.clear();
    });
  }

  @override
  void initState() {
    super.initState();

    topicFocus = FocusNode(
      onKeyEvent: (FocusNode node, KeyEvent event) {
        if (event is KeyDownEvent) {
          print("key");
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            print(topicController.selection.baseOffset);
            print(topicController.text.length);
            if (topicController.selection.baseOffset ==
                topicController.text.length) {
              saveTopic(topicController.text, activeRowId);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                infoFocus.requestFocus();
              });
              infoController.selection = TextSelection.collapsed(offset: 0);
            }
          } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            print("u");
            if (topicController.selection.baseOffset == 0) {
              saveTopic(topicController.text, activeRowId);

              //  since we on diff row now,
              //  set active row id to: not this one
              activeRowId = null;

              selectRowForEdit(currrows![currindex! - 1]);

              topicFocus.unfocus();
              Future.delayed(Duration(milliseconds: 50), () {
                topicFocus.requestFocus();
              });
            }
          } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            print("d");
            if (topicController.selection.baseOffset ==
                topicController.text.length) {
              saveTopic(topicController.text, activeRowId);

              //  since we on diff row now,
              //  set active row id to: not this one
              activeRowId = null;

              selectRowForEdit(currrows![currindex! + 1]);

              topicController.selection = TextSelection.collapsed(offset: 0);

              topicFocus.unfocus();
              Future.delayed(Duration(milliseconds: 50), () {
                topicFocus.requestFocus();
              });
            }
          }
        }
        return KeyEventResult.ignored;
      },
    );

    infoFocus = FocusNode(
      onKeyEvent: (FocusNode node, KeyEvent event) {
        if (event is KeyDownEvent) {
          print("key");
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            print("l");
            if (infoController.selection.baseOffset == 0) {
              saveInfo(infoController.text, activeRowId);
              topicController.selection = TextSelection.collapsed(
                offset: topicController.text.length,
              );

              Future.delayed(Duration(milliseconds: 100), () {
                topicFocus.requestFocus();
              });
            }
          } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            print("u");
            if (infoController.selection.baseOffset == 0) {
              saveInfo(infoController.text, activeRowId);

              //  since we on diff row now,
              //  set active row id to: not this one
              activeRowId = null;

              selectRowForEdit(currrows![currindex! - 1]);

              infoFocus.unfocus();
              Future.delayed(Duration(milliseconds: 50), () {
                infoFocus.requestFocus();
              });
            }
          } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            print("d");
            if (infoController.selection.baseOffset ==
                infoController.text.length) {
              saveInfo(infoController.text, activeRowId);

              //  since we on diff row now,
              //  set active row id to: not this one
              activeRowId = null;

              selectRowForEdit(currrows![currindex! + 1]);

              infoController.selection = TextSelection.collapsed(offset: 0);

              infoFocus.unfocus();
              Future.delayed(Duration(milliseconds: 50), () {
                infoFocus.requestFocus();
              });
            }
          } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            print("d");
            if (infoController.selection.baseOffset ==
                infoController.text.length) {
              saveInfo(infoController.text, activeRowId);

              //  since we on diff row now,
              //  set active row id to: not this one
              activeRowId = null;

              selectRowForEdit(currrows![currindex! + 1]);

              infoController.selection = TextSelection.collapsed(offset: 0);

              infoFocus.unfocus();
              Future.delayed(Duration(milliseconds: 50), () {
                infoFocus.requestFocus();
              });
            }
          }
        }
        return KeyEventResult.ignored;
      },
    );
  }

  void toggleItalics(TextEditingController controller) {
    if (controller.selection.textBefore(controller.text).endsWith('*') &&
        controller.selection.textAfter(controller.text).startsWith('*')) {
      final newText =
          controller.selection
              .textBefore(controller.text)
              .substring(
                0,
                controller.selection.textBefore(controller.text).length - 1,
              ) +
          controller.selection.textInside(controller.text) +
          controller.selection.textAfter(controller.text).substring(1);

      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: controller.selection.start - 1,
          extentOffset: controller.selection.end - 1,
        ),
      );
    } else {
      final newText =
          '${controller.selection.textBefore(controller.text)}*${controller.selection.textInside(controller.text)}*${controller.selection.textAfter(controller.text)}';
      controller.value = TextEditingValue(
        text: newText,
        selection: controller.selection.isCollapsed
            ? TextSelection.collapsed(offset: controller.selection.start + 1)
            : TextSelection(
                baseOffset: controller.selection.start + 1,
                extentOffset: controller.selection.end + 1,
              ),
      );
    }
  }

  void toggleBold(TextEditingController controller) {
    if (controller.selection.textBefore(controller.text).endsWith('**') &&
        controller.selection.textAfter(controller.text).startsWith('**')) {
      final newText =
          controller.selection
              .textBefore(controller.text)
              .substring(
                0,
                controller.selection.textBefore(controller.text).length - 2,
              ) +
          controller.selection.textInside(controller.text) +
          controller.selection.textAfter(controller.text).substring(2);

      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: controller.selection.start - 2,
          extentOffset: controller.selection.end - 2,
        ),
      );
    } else {
      final newText =
          '${controller.selection.textBefore(controller.text)}**${controller.selection.textInside(controller.text)}**${controller.selection.textAfter(controller.text)}';
      controller.value = TextEditingValue(
        text: newText,
        selection: controller.selection.isCollapsed
            ? TextSelection.collapsed(offset: controller.selection.start + 1)
            : TextSelection(
                baseOffset: controller.selection.start + 2,
                extentOffset: controller.selection.end + 2,
              ),
      );
    }
  }

  toggleList(TextEditingController controller) {
    final text = controller.text;
    int offset = controller.selection.start;
    int cursorpos = controller.selection.end;
    bool added = false;
    bool removed = false;

    final before = text.substring(0, offset);
    var last ='\n'.allMatches(before).lastOrNull;
    var linestart = last != null? last.end : 0;

    print(linestart);
      String newstr = "";
    if (linestart!=offset){
      if(text.substring(linestart,min(linestart+2,text.length)) == "- "){
        newstr += text.substring(0,linestart);
        newstr += text.substring(linestart+2,offset);
        cursorpos -= 2;
        removed = true;

      }else{
        newstr += text.substring(0,min(linestart,text.length));
        newstr += "- ";
        newstr += text.substring(linestart,offset);
        cursorpos += 2;
        added = true;
      }
    }else{
      newstr = controller.selection.textBefore(text);
    }

    offset = controller.selection.start;

    final select = controller.selection.textInside(text);
    final lineRegex = RegExp(r'^.*$', multiLine: true);
    final matches = lineRegex.allMatches(select);
    final List<String> lines = matches.map((m) => m.group(0)!).toList();

    String br = "";
    if(removed || added){
      lines.removeAt(0);
      br = "\n";
    }
    for(final line in lines){
      print("line: ${line}");
      if(!removed && line.substring(0,min(line.length,2)) != "- "){
        newstr += br+"- ";
        cursorpos += 2;
        added = true;
        newstr += line;
      }else{
        if(!added && line.substring(0,min(line.length,2)) == "- "){
          newstr += br+line.substring(2);
          removed = true;
        }
        else{
          newstr += br+line;
        }
      }
      print("newstr: \n${newstr}");
      br = "\n";
    }

    newstr += controller.selection.textAfter(text);
    print("newstr: \n${newstr}");

    
    controller.text = newstr;
    controller.selection = TextSelection.collapsed(offset: cursorpos);
  }

  TextSpan formatText(text, {TextStyle? style}) {
    text = "${text}";
    final List<InlineSpan> children = [];
    // Matches **bold** or *italic*
    final regex = RegExp(r'(\*\*[\s\S]*?\*\*|\*[\s\S]*?\*)');

    text.splitMapJoin(
      regex,
      onMatch: (Match match) {
        final matchText = match[0]!;
        if (matchText.length >= 4 && matchText.startsWith('**') && matchText.endsWith('**')) {
          children.add(
            TextSpan(
              text: matchText.substring(min(2,matchText.length), max(matchText.length - 2,0)),
              style: style?.copyWith(fontWeight: FontWeight.bold),
            ),
          );
        } else if (matchText.length >= 2 && matchText.startsWith('*') && matchText.endsWith('*')) {
          children.add(
            TextSpan(
              text: matchText.substring(min(1,matchText.length), max(matchText.length - 1,0)),
              style: style?.copyWith(fontStyle: FontStyle.italic),
            ),
          );
        }
        return '';
      },
      onNonMatch: (String nonMatch) {
        children.add(TextSpan(text: nonMatch, style: style));
        return '';
      },
    );

    return TextSpan(style: style, children: children);
  }

  //  BUILD METHOD - updated by FRONTEND (taking my lifeforce rn)
  Widget build(BuildContext context) {
    final TextEditingController searchController = TextEditingController();
    const double spacing = 30.0;
    const double leftColWidth = 210.0;
    final Color activeOverlay = AppColors.forwardBlue.withAlpha(50);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: UiBuilder.appBarBuilder(this, "Note Editor", accessNote: true, enableSearch: true, inSearch: searchController), // no on search logic yet? (FRONTEND)
      drawer: UiBuilder.drawerBuilder(this),
      body: Container(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 750,
                height: 45,
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.tops,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textMain.withAlpha(15),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                //FRONTEND: Buttons proper
                child: Row(
                  children: [
                    IconButton(
                      tooltip: "Bold",
                      icon: Icon(
                        Icons.format_bold_rounded,
                        size: 20,
                        color: AppColors.textMain,
                      ),
                      constraints: BoxConstraints(),
                      padding: EdgeInsets.all(6),
                      onPressed: () {
                        if (topicFocus.hasFocus)
                          toggleBold(topicController);
                        else if (infoFocus.hasFocus)
                          toggleBold(infoController);
                      },
                    ),
                    IconButton(
                      tooltip: "Italic",
                      icon: Icon(
                        Icons.format_italic_rounded,
                        size: 20,
                        color: AppColors.textMain,
                      ),
                      constraints: BoxConstraints(),
                      padding: EdgeInsets.all(6),
                      onPressed: () {
                        if (topicFocus.hasFocus)
                          toggleItalics(topicController);
                        else if (infoFocus.hasFocus)
                          toggleItalics(infoController);
                      },
                    ),
                    IconButton(
                      tooltip: "List",
                      icon: Icon(
                        Icons.format_list_bulleted_rounded,
                        size: 20,
                        color: AppColors.textMain,
                      ),
                      constraints: BoxConstraints(),
                      padding: EdgeInsets.all(6),
                      onPressed: () {
                        if (topicFocus.hasFocus)
                          toggleList(topicController);
                        else if (infoFocus.hasFocus)
                          toggleList(infoController);
                      },
                    ),
                    Container(
                      height: 20,
                      width: 1,
                      margin: EdgeInsets.symmetric(horizontal: 10),
                      color: AppColors.borders,
                    ),
                    TextButton.icon(
                      icon: Icon(
                        Icons.add_rounded,
                        size: 20,
                        color: AppColors.forwardBlue,
                      ),
                      label: Text(
                        "New Line",
                        style: TextStyle(
                          color: AppColors.forwardBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () async {
                        if (activeRowId != null) {
                          await saveActiveRow();
                        }
                        String newId = await editor.addContentRow(
                          this,
                          noteId: widget.noteId,
                        );
                        setState(() {
                          activeRowId = newId;
                          currindex = currrows!.length;
                          topicController.clear();
                          infoController.clear();
                        });
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          topicFocus.requestFocus();
                        });
                      },
                    ),
                    Spacer(),
                    if (activeRowId != null)
                      TextButton.icon(
                        icon: Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: AppColors.flashcards,
                        ),
                        label: Text(
                          "Save",
                          style: TextStyle(
                            color: AppColors.flashcards,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => saveActiveRow(),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 15),
              Column(
                children: [
                  Container(
                    width: 750,
                    height: 750,
                    decoration: BoxDecoration(
                      color: AppColors.tops,
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textMain.withAlpha(25),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(minHeight: 750),
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: CornellPaper(
                                spacing: spacing,
                                divider: leftColWidth,
                                topOffset: 90.0,
                                lColor: AppColors.borders.withAlpha(140),
                                dColor: AppColors.textMain,
                              ),
                              child: Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    top: spacing,
                                    bottom: spacing,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      //  TITLE INPUT
                                      Padding(
                                        padding: EdgeInsets.only(
                                          left: leftColWidth + 20,
                                          right: 20,
                                        ),
                                        child: StreamBuilder<Note>(
                                          stream: NoteEditor().streamNote(
                                            this,
                                            widget.noteId,
                                          ),
                                          //  builder boilerplate
                                          builder: (context, snapshot) {
                                            if (!snapshot.hasData) {
                                              noteTitle = null;
                                            } else {
                                              noteTitle = snapshot.data!.title;
                                              titleController.value =
                                                  titleController.value
                                                      .copyWith(
                                                        text: noteTitle,
                                                        //selection: TextSelection.collapsed(offset: noteTitle!.length),
                                                      );
                                            }
                                            return activeRowId == null
                                                ? TextField(
                                                    maxLines: null,
                                                    controller: titleController,
                                                    style: TextStyle(
                                                      color: AppColors.textMain,
                                                      fontSize: 30,
                                                      height: 1,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                                    decoration: InputDecoration(
                                                      hintText: "Edit Title",
                                                      hintStyle: TextStyle(
                                                        color: AppColors
                                                            .textMain
                                                            .withAlpha(100),
                                                        fontSize: 30,
                                                        height: 1,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                      ),
                                                      border: InputBorder.none,
                                                      isDense: true,
                                                      contentPadding:
                                                          EdgeInsets.zero,
                                                    ),
                                                    //  SAVE TITLE
                                                    onTapOutside: (v) async {
                                                      String value =
                                                          titleController.text;
                                                      if (value
                                                          .trim()
                                                          .isNotEmpty) {
                                                        //  updateNoteTitle from my note_editor.dart
                                                        await editor
                                                            .updateNoteTitle(
                                                              this,
                                                              //  get noteId passed in stateful widget
                                                              widget.noteId,
                                                              //  then update title
                                                              value.trim(),
                                                            );
                                                        setState(() {
                                                          noteTitle = value
                                                              .trim();
                                                        });
                                                      }
                                                    },
                                                    onSubmitted: (v) async {
                                                      String value =
                                                          titleController.text;
                                                      if (value
                                                          .trim()
                                                          .isNotEmpty) {
                                                        //  updateNoteTitle from my note_editor.dart
                                                        await editor
                                                            .updateNoteTitle(
                                                              this,
                                                              //  get noteId passed in stateful widget
                                                              widget.noteId,
                                                              //  then update title
                                                              value.trim(),
                                                            );
                                                        setState(() {
                                                          noteTitle = value
                                                              .trim();
                                                        });
                                                      }
                                                    },
                                                  )
                                                : GestureDetector(
                                                    onTap: () => {
                                                      saveActiveRow(),
                                                    },
                                                    child: Container(
                                                      child: Text(
                                                        noteTitle ??
                                                            "Untitled Note",
                                                        style: TextStyle(
                                                          color: AppColors
                                                              .textMain,
                                                          fontSize: 30,
                                                          height: 1,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                          },
                                        ),
                                      ),
                                      SizedBox(height: spacing),
                                      //  LIVE LIST of ALL ROWS (TOPIC + INFO)
                                      StreamBuilder<List<ContentItem>>(
                                        stream: editor.streamContentItems(
                                          this,
                                          widget.noteId,
                                        ),
                                        builder: (context, snapshot) {
                                          //  check for errors
                                          if (snapshot.hasError) {
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                left: leftColWidth + 20,
                                                right: 20,
                                              ),
                                              child: Text(
                                                "Something went wrong: ${snapshot.error}",
                                              ),
                                            );
                                          }
                                          if (!snapshot.hasData) {
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                left: leftColWidth + 20,
                                                right: 20,
                                              ),
                                              child: Text("Loading rows..."),
                                            );
                                          }

                                          //  start with an inital row
                                          List<ContentItem> rows =
                                              snapshot.data!;
                                          currrows = rows;
                                          if (rows.isEmpty) {
                                            if (!hasCreatedInitialRow) {
                                              hasCreatedInitialRow = true;

                                              //  create initial row + set its id as the active id
                                              editor
                                                  .addContentRow(
                                                    this,
                                                    noteId: widget.noteId,
                                                  )
                                                  .then((newRowId) {
                                                    hasCreatedInitialRow =
                                                        false;

                                                    //  set this as the currently active row
                                                    setState(() {
                                                      activeRowId = newRowId;
                                                      topicController.clear();
                                                      infoController.clear();
                                                    });

                                                    //  same thing as while ago: wait + change focus
                                                    WidgetsBinding.instance
                                                        .addPostFrameCallback((
                                                          _,
                                                        ) {
                                                          topicFocus
                                                              .requestFocus();
                                                        });
                                                  });
                                            }
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                left: leftColWidth + 20,
                                                right: 20,
                                              ),
                                              child: Text(
                                                "Creating first row...",
                                              ),
                                            );
                                          }

                                          //  creates list for rows
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: rows.asMap().entries.map((
                                              entry,
                                            ) {
                                              int index = entry.key;
                                              //  get current item being drawn
                                              ContentItem item = entry.value;

                                              //  this is true if this specific row is active
                                              bool isActive =
                                                  item.id == activeRowId;

                                              return Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  //FRONTEND: Left Side (TOPIC)
                                                  Container(
                                                    width: leftColWidth,
                                                    constraints: BoxConstraints(
                                                      minHeight: spacing,
                                                    ),
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 16,
                                                        ),
                                                    alignment:
                                                        Alignment.topRight,
                                                    child: isActive
                                                        ? Container(
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      10,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  activeOverlay,
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    5,
                                                                  ),
                                                            ),
                                                            child: CallbackShortcuts(
                                                              bindings: <ShortcutActivator, VoidCallback>{
                                                                const SingleActivator(
                                                                  LogicalKeyboardKey
                                                                      .keyB,
                                                                  control: true,
                                                                ): () => toggleBold(
                                                                  topicController,
                                                                ),
                                                                const SingleActivator(
                                                                  LogicalKeyboardKey
                                                                      .keyB,
                                                                  meta: true,
                                                                ): () => toggleBold(
                                                                  topicController,
                                                                ),
                                                                const SingleActivator(
                                                                  LogicalKeyboardKey
                                                                      .keyI,
                                                                  control: true,
                                                                ): () =>
                                                                    toggleItalics(
                                                                      topicController,
                                                                    ),
                                                                const SingleActivator(
                                                                  LogicalKeyboardKey
                                                                      .keyI,
                                                                  meta: true,
                                                                ): () =>
                                                                    toggleItalics(
                                                                      topicController,
                                                                    ),
                                                                const SingleActivator(
                                                                  LogicalKeyboardKey
                                                                      .digit8,
                                                                  control: true,
                                                                ): () =>
                                                                    toggleList(
                                                                      topicController,
                                                                    ),
                                                                const SingleActivator(
                                                                  LogicalKeyboardKey
                                                                      .digit8,
                                                                  meta: true,
                                                                ): () =>
                                                                    toggleList(
                                                                      topicController,
                                                                    ),
                                                              
                                                              },
                                                              child: TextField(
                                                                //  bind to its own controller and focus
                                                                onTapOutside: (
                                                                  v,
                                                                ) {},
                                                                // (v) {
                                                                //   saveActiveRow();
                                                                // },
                                                                controller:
                                                                    topicController,
                                                                focusNode:
                                                                    topicFocus,
                                                                textAlign:
                                                                    TextAlign
                                                                        .right,
                                                                maxLines: null,
                                                                decoration: InputDecoration(
                                                                  border:
                                                                      InputBorder
                                                                          .none,
                                                                  contentPadding:
                                                                      EdgeInsets
                                                                          .zero,
                                                                  hintText:
                                                                      "Topic",
                                                                  isDense: true,
                                                                ),
                                                                style: TextStyle(
                                                                  color: AppColors
                                                                      .textMain,
                                                                  fontSize: 15,
                                                                  height: 2.0,
                                                                  leadingDistribution:
                                                                      TextLeadingDistribution
                                                                          .even,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w900,
                                                                ),
                                                                //  TO INFORMATION if double space
                                                                onChanged: (value) async {
                                                                  if (value
                                                                      .endsWith(
                                                                        '  ',
                                                                      )) {
                                                                    //  erase the spaces
                                                                    String
                                                                    cleanedTopic =
                                                                        value.substring(
                                                                          0,
                                                                          value.length -
                                                                              2,
                                                                        );
                                                                    //  set
                                                                    topicController
                                                                            .text =
                                                                        cleanedTopic;
                                                                    topicController
                                                                        .selection = TextSelection.collapsed(
                                                                      offset: cleanedTopic
                                                                          .length,
                                                                    );

                                                                    saveTopic(
                                                                      cleanedTopic,
                                                                      item.id,
                                                                    );

                                                                    //  jump cursor from Topic -> respective Info
                                                                    infoFocus
                                                                        .requestFocus();
                                                                  }
                                                                },
                                                              ),
                                                            ),
                                                          )
                                                        //  OTHERWISE*, show text that can detect gestures (spelling corrected by FRONTEND)
                                                        : GestureDetector(
                                                            onTap: () {
                                                              selectRowForEdit(
                                                                item,
                                                              );
                                                              WidgetsBinding
                                                                  .instance
                                                                  .addPostFrameCallback((
                                                                    duration,
                                                                  ) {
                                                                    topicFocus
                                                                        .requestFocus();
                                                                  });
                                                            },
                                                            child:
                                                                item
                                                                    .topic
                                                                    .isEmpty
                                                                ? Text(
                                                                    "Untitled Topic",
                                                                    textAlign:
                                                                        TextAlign
                                                                            .right,
                                                                    style: TextStyle(
                                                                      color: AppColors
                                                                          .textMain
                                                                          .withAlpha(
                                                                            50,
                                                                          ),
                                                                      fontSize:
                                                                          15,
                                                                      height:
                                                                          2.0,
                                                                      leadingDistribution:
                                                                          TextLeadingDistribution
                                                                              .even,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w900,
                                                                    ),
                                                                  )
                                                                : Text.rich(
                                                                    // TextSpan(text:item.topic))
                                                                    formatText(
                                                                      item.topic,
                                                                      style: TextStyle(
                                                                        color: AppColors
                                                                            .textMain,
                                                                        fontSize:
                                                                            15,
                                                                        height:
                                                                            2.0,
                                                                        leadingDistribution:
                                                                            TextLeadingDistribution.even,
                                                                        fontWeight:
                                                                            FontWeight.w900,
                                                                      ),
                                                                    ),
                                                                  ),
                                                          ),
                                                  ),
                                                  //FRONTEND: Right Side (INFO)
                                                  Expanded(
                                                    child: Container(
                                                      constraints:
                                                          BoxConstraints(
                                                            minHeight: spacing,
                                                          ),
                                                      color: isActive
                                                          ? activeOverlay
                                                          : Colors.transparent,
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 20,
                                                          ),
                                                      child: isActive
                                                          //  IF being used, then show TextFields
                                                          ? Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Expanded(
                                                                  child: CallbackShortcuts(
                                                                    bindings: <ShortcutActivator, VoidCallback>{
                                                                      const SingleActivator(
                                                                        LogicalKeyboardKey
                                                                            .keyB,
                                                                        control:
                                                                            true,
                                                                      ): () =>
                                                                          toggleBold(
                                                                            infoController,
                                                                          ),
                                                                      const SingleActivator(
                                                                        LogicalKeyboardKey
                                                                            .keyB,
                                                                        meta:
                                                                            true,
                                                                      ): () =>
                                                                          toggleBold(
                                                                            infoController,
                                                                          ),
                                                                      const SingleActivator(
                                                                        LogicalKeyboardKey
                                                                            .keyI,
                                                                        control:
                                                                            true,
                                                                      ): () =>
                                                                          toggleItalics(
                                                                            infoController,
                                                                          ),
                                                                      const SingleActivator(
                                                                        LogicalKeyboardKey
                                                                            .keyI,
                                                                        meta:
                                                                            true,
                                                                      ): () =>
                                                                          toggleItalics(
                                                                            infoController,
                                                                          ),
                                                                        const SingleActivator(
                                                                  LogicalKeyboardKey
                                                                      .digit8,
                                                                  control: true,
                                                                ): () =>
                                                                    toggleList(
                                                                      infoController,
                                                                    ),
                                                                const SingleActivator(
                                                                  LogicalKeyboardKey
                                                                      .digit8,
                                                                  meta: true,
                                                                ): () =>
                                                                    toggleList(
                                                                      infoController,
                                                                    ),
                                                              
                                                                    },
                                                                    child: TextField(
                                                                      //  bind to its own controller and focus
                                                                      onTapOutside:
                                                                          (
                                                                            v,
                                                                          ) {},
                                                                      // (v) {
                                                                      //   saveActiveRow();
                                                                      // },
                                                                      controller:
                                                                          infoController,
                                                                      focusNode:
                                                                          infoFocus,
                                                                      maxLines:
                                                                          null,
                                                                      decoration: InputDecoration(
                                                                        hintText: "Information",
                                                                        isDense:
                                                                            true,
                                                                        border:
                                                                            InputBorder.none,
                                                                        contentPadding:
                                                                            EdgeInsets.zero,
                                                                      ),
                                                                      style: TextStyle(
                                                                        color: AppColors
                                                                            .textMain,
                                                                        fontSize:
                                                                            15,
                                                                        height:
                                                                            2.0,
                                                                        leadingDistribution:
                                                                            TextLeadingDistribution.even,
                                                                      ),

                                                                      //  NEXT TOPIC if double space
                                                                      onChanged: (value) async {
                                                                        if (value
                                                                            .endsWith(
                                                                              '  ',
                                                                            )) {
                                                                          //  erase the spaces
                                                                          String
                                                                          cleanedInfo = value.substring(
                                                                            0,
                                                                            value.length -
                                                                                2,
                                                                          );
                                                                          //  set
                                                                          infoController.text =
                                                                              cleanedInfo;
                                                                          infoController
                                                                              .selection = TextSelection.collapsed(
                                                                            offset:
                                                                                cleanedInfo.length,
                                                                          );

                                                                          saveInfo(
                                                                            cleanedInfo,
                                                                            item.id,
                                                                          );
                                                                          //  since we on diff row now,
                                                                          //  set active row id to: not this one
                                                                          activeRowId =
                                                                              null;

                                                                          //  two options:
                                                                          //  (1) if another row exists below, jump to its TOPIC
                                                                          //  (2) if not, make a new one right below like QUIZLET and THEN
                                                                          //  jump to its TOPIC
                                                                          if (index + 1 <
                                                                              rows.length) {
                                                                            await selectRowForEdit(
                                                                              rows[index + 1],
                                                                            );
                                                                            WidgetsBinding.instance.addPostFrameCallback((
                                                                              duration,
                                                                            ) {
                                                                              topicFocus.requestFocus();
                                                                            });
                                                                          } else {
                                                                            //  prepare id of new row
                                                                            String
                                                                            newId = await editor.addContentRow(
                                                                              this,
                                                                              noteId: widget.noteId,
                                                                            );

                                                                            setState(() {
                                                                              activeRowId = newId;
                                                                              topicController.clear();
                                                                              infoController.clear();
                                                                            });

                                                                            //  focus
                                                                            WidgetsBinding.instance.addPostFrameCallback((
                                                                              _,
                                                                            ) {
                                                                              topicFocus.requestFocus();
                                                                            });
                                                                          }
                                                                        }
                                                                        if (value
                                                                            .endsWith(
                                                                              '\n\n',
                                                                            )) {
                                                                          //  erase the spaces
                                                                          String
                                                                          cleanedInfo = value.substring(
                                                                            0,
                                                                            value.length -
                                                                                2,
                                                                          );
                                                                          //  set
                                                                          infoController.text =
                                                                              cleanedInfo;
                                                                          infoController
                                                                              .selection = TextSelection.collapsed(
                                                                            offset:
                                                                                cleanedInfo.length,
                                                                          );

                                                                          //  SAVE PROGRESS to firestore
                                                                          await editor.updateContentRow(
                                                                            this,
                                                                            noteId:
                                                                                widget.noteId,
                                                                            contentId:
                                                                                item.id,
                                                                            topic:
                                                                                topicController.text,
                                                                            information:
                                                                                cleanedInfo,
                                                                          );

                                                                          //  since we on diff row now,
                                                                          //  set active row id to: not this one
                                                                          activeRowId =
                                                                              null;

                                                                          //  two options:
                                                                          //  (2) if not, make a new one right below like QUIZLET and THEN
                                                                          //  jump to its TOPIC
                                                                          {
                                                                            //  prepare id of new row
                                                                            String
                                                                            newId = await editor.addContentRow(
                                                                              this,
                                                                              noteId: widget.noteId,
                                                                              topic: item.topic,
                                                                              position: item.position + 1,
                                                                            );

                                                                            setState(() {
                                                                              activeRowId = newId;
                                                                              infoController.clear();
                                                                            });

                                                                            //  focus
                                                                            WidgetsBinding.instance.addPostFrameCallback((
                                                                              _,
                                                                            ) {
                                                                              infoFocus.requestFocus();
                                                                            });
                                                                          }
                                                                        }
                                                                      },
                                                                    ),
                                                                  ),
                                                                ),

                                                                //  FRONTEND: Row Buttons
                                                                SizedBox(
                                                                  height:
                                                                      spacing,
                                                                  child: Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      //  BUTTON FOR INSERTING ABOVE THE NOTE
                                                                      Tooltip(
                                                                        message: "Insert Above",
                                                                        child: InkWell(
                                                                          borderRadius:
                                                                              BorderRadius.circular(
                                                                                4,
                                                                              ),
                                                                          onTap: () async {
                                                                            if (activeRowId !=
                                                                                null) {
                                                                              await saveActiveRow();
                                                                            }

                                                                            //  create id of new roww
                                                                            //  (same as this one being pressed cz it's above)
                                                                            //  and everything below it gets updated by +1
                                                                            String
                                                                            newId = await editor.addContentRow(
                                                                              this,
                                                                              noteId: widget.noteId,
                                                                              topic: '',
                                                                              information: '',
                                                                              position: item.position,
                                                                            );

                                                                            setState(() {
                                                                              activeRowId = newId;
                                                                              topicController.clear();
                                                                              infoController.clear();
                                                                            });

                                                                            //  yeah same thing: change focus after waiting a bit
                                                                            WidgetsBinding.instance.addPostFrameCallback((
                                                                              _,
                                                                            ) {
                                                                              topicFocus.requestFocus();
                                                                            });
                                                                          },
                                                                          child: Padding(
                                                                            padding: EdgeInsets.all(
                                                                              4,
                                                                            ),
                                                                            child: Icon(
                                                                              Icons.add_circle_outline,
                                                                              size: 20,
                                                                              color: AppColors.forwardBlue,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),

                                                                      //  BUTTON FOR EDITING
                                                                      //  if this row is active, save it.
                                                                      //  otherwise, open for editing and showw 'Edit'
                                                                      Tooltip(
                                                                        message:
                                                                            isActive
                                                                            ? "Save"
                                                                            : "Edit",
                                                                        child: InkWell(
                                                                          borderRadius:
                                                                              BorderRadius.circular(
                                                                                4,
                                                                              ),
                                                                          onTap: () async {
                                                                            if (isActive) {
                                                                              await saveActiveRow();
                                                                            } else {
                                                                              await selectRowForEdit(
                                                                                item,
                                                                              );
                                                                              WidgetsBinding.instance.addPostFrameCallback((duration) {
                                                                                topicFocus.requestFocus();
                                                                              });
                                                                            }
                                                                          },
                                                                          child: Padding(
                                                                            padding: EdgeInsets.all(
                                                                              4,
                                                                            ),
                                                                            child: Icon(
                                                                              Icons.check_rounded,
                                                                              size: 20,
                                                                              color: AppColors.flashcards,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),

                                                                      //  BUTTON FOR DELETING
                                                                      Tooltip(
                                                                        message: "Delete",
                                                                        child: InkWell(
                                                                          borderRadius:
                                                                              BorderRadius.circular(
                                                                                4,
                                                                              ),
                                                                          onTap: () async {
                                                                            //  if deleting active row then clear activeid first
                                                                            //  then gaur
                                                                            if (activeRowId ==
                                                                                item.id) {
                                                                              setState(() {
                                                                                activeRowId = null;
                                                                                topicController.clear();
                                                                                infoController.clear();
                                                                              });
                                                                            }
                                                                            //  then gaur (1)
                                                                            await editor.deleteContentRow(
                                                                              this,
                                                                              noteId: widget.noteId,
                                                                              contentId: item.id,
                                                                            );
                                                                          },
                                                                          child: Padding(
                                                                            padding: EdgeInsets.all(
                                                                              4,
                                                                            ),
                                                                            child: Icon(
                                                                              Icons.delete_outline_rounded,
                                                                              size: 20,
                                                                              color: AppColors.backwardRed,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            )
                                                          :
                                                            //  OTHERWISE*, show text that can detect gestures (spelling corrected by FRONTEND)
                                                            GestureDetector(
                                                              onTap: () {
                                                                selectRowForEdit(
                                                                  item,
                                                                );
                                                                WidgetsBinding
                                                                    .instance
                                                                    .addPostFrameCallback((
                                                                      duration,
                                                                    ) {
                                                                      topicFocus
                                                                          .requestFocus();
                                                                    });
                                                              },
                                                              child:
                                                                  item
                                                                      .information
                                                                      .isEmpty
                                                                  ? Text(
                                                                      "Click to add information...",
                                                                      textAlign:
                                                                          TextAlign
                                                                              .left,
                                                                      style: TextStyle(
                                                                        color: AppColors
                                                                            .textMain
                                                                            .withAlpha(
                                                                              50,
                                                                            ),
                                                                        fontSize:
                                                                            15,
                                                                        height:
                                                                            2.0,
                                                                        leadingDistribution:
                                                                            TextLeadingDistribution.even,
                                                                      ),
                                                                    )
                                                                  : Text.rich(
                                                                      // TextSpan(text:item.topic))
                                                                      formatText(
                                                                        item.information,
                                                                        style: TextStyle(
                                                                          color:
                                                                              AppColors.textMain,
                                                                          fontSize:
                                                                              15,
                                                                          height:
                                                                              2.0,
                                                                          leadingDistribution:
                                                                              TextLeadingDistribution.even,
                                                                        ),
                                                                      ),
                                                                    ),
                                                            ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }).toList(),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void setTitle(str) {
    setState(() {
      noteTitle = str;
    });
  }
}

//FRONTEND: Cornell Sheet
class CornellPaper extends CustomPainter {
  final double spacing;
  final double divider;
  final double topOffset;
  final Color lColor;
  final Color dColor;

  CornellPaper({
    this.spacing = 30.0,
    this.divider = 210.0,
    this.topOffset = 90.0,
    required this.lColor,
    required this.dColor,
  });

  @override
  void paint(Canvas c, Size s) {
    final paint = Paint();
    paint.color = lColor;
    paint.strokeWidth = 1.0;
    for (double i = spacing; i < s.height; i += spacing) {
      c.drawLine(Offset(divider, i), Offset(s.width, i), paint);
    }

    final dividerPaint = Paint();
    dividerPaint.color = dColor;
    dividerPaint.strokeWidth = 2.0;
    c.drawLine(Offset(divider, 0), Offset(divider, s.height), dividerPaint);
  }

  @override
  bool shouldRepaint(covariant CornellPaper oldDelegate) {
    return oldDelegate.spacing != spacing ||
        oldDelegate.divider != divider ||
        oldDelegate.lColor != lColor ||
        oldDelegate.dColor != dColor;
  }
}
