import 'dart:async';
import 'dart:convert';

import 'package:chat_app/core/connection/connection_checker.dart';
import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/core/constants/network_constants.dart';
import 'package:chat_app/core/errors/firebase/firebase_exception_extension.dart';
import 'package:chat_app/core/services/local/native_channel_service.dart';
import 'package:chat_app/core/services/network/firebase_helper.dart';
import 'package:chat_app/core/errors/failures.dart';
import 'package:chat_app/domains/entities/chat.dart';
import 'package:chat_app/domains/entities/chat_details.dart';
import 'package:chat_app/domains/entities/unread_message.dart';
import 'package:chat_app/domains/entities/user.dart' as u;
import 'package:chat_app/domains/mappers/chat_mapper.dart';
import 'package:chat_app/domains/mappers/user_mapper.dart';
import 'package:chat_app/domains/models/chat_model.dart';
import 'package:chat_app/domains/models/user_model.dart';
import 'package:chat_gpt_flutter/chat_gpt_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

abstract class NetworkRepo {
  ///Variables
  ///Methods
  static Stream<DocumentSnapshot<Map<String, dynamic>>> getChatStream(
      {required String chatId}) async* {
    yield* FirebaseHelper.addDocStream(
        collection: NetworkConstants.chatsCollection, docId: chatId);
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getUnreadMessagesStream() async*{
    yield* FirebaseHelper.addCollectionStream(
        collection1: NetworkConstants.usersCollection,
        collection2: NetworkConstants.unreadMessagesCollection,
        docId: FirebaseAuth.instance.currentUser?.uid ?? '');
/*    unreadMessagesStream.listen(
      (event) {
        unreadMessages.value = event.docs
            .map<UnreadMessage>(
              (doc) => UnreadMessage(
                  uid: doc.id,
                  count: doc.data()[AppKeys.unreadMessagesCountKey]),
            )
            .toList();
      },
    );*/
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>>
      getCurrentUserInfoStream() async* {
    yield* FirebaseHelper.addDocStream(
        collection: NetworkConstants.usersCollection,
        docId: FirebaseAuth.instance.currentUser?.uid);
  }

  static Stream<User?> getAuthStateStream() async* {
    yield* FirebaseHelper.addAuthStream();
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>>
      getCurrentReceiverUserUnreadMessagesStream(
          {required String userId}) async* {
    yield* FirebaseHelper.addNestedDocStream(
      collection1: NetworkConstants.usersCollection,
      collection2: NetworkConstants.unreadMessagesCollection,
      docId2: userId,
      docId1: FirebaseAuth.instance.currentUser?.uid ?? '',
    );
  }

  static Stream<RemoteMessage?>
      getNotificationStreamInBackgroundModeWhenOpenApp() async* {
    yield* FirebaseHelper.getNotificationInBackgroundModeWhenOpenApp();
  }

  static Stream<RemoteMessage?> getNotificationStreamInForegroundMode() async* {
    yield* FirebaseHelper.getNotificationStreamInForegroundMode();
  }

  static void addActionWhenReceiveNotificationInBackgroundOrTerminateMode(
      {required BackgroundMessageHandler action}) {
    FirebaseHelper.getNotificationInBackgroundOrTerminateMode(
        actionWhenReceiveNotification: action);
  }

  static Future<Either<Failure, String>> uploadAndSaveUserProfileImage({
    required String imagePath,
    required String imageStoragePath,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final imageUrl = await FirebaseHelper.uploadFileToFirebaseStorage(
            storagePath:
                '${NetworkConstants.imagesFolder}/${FirebaseAuth.instance.currentUser?.uid ?? ''}/$imageStoragePath',
            filePath: imagePath);
        await FirebaseHelper.updateUser(photoUrl: imageUrl);
        await FirebaseHelper.updateData(
            collection: NetworkConstants.usersCollection,
            docId: FirebaseAuth.instance.currentUser!.uid,
            data: {
              'image': imageUrl,
            });
        return Right(imageUrl);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, RemoteMessage>>
      getNotificationInTerminateModeWhenOpenApp() async {
    if (await ConnectionChecker.isConnected) {
      try {
        final notificationInfo =
            await FirebaseHelper.getNotificationInTerminateModeWhenOpenApp();
        return Right(notificationInfo);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } on Exception catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, u.User>> signUpUser({
    required u.User userInfo,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentDeviceToken = await getCurrentDeviceToken();
        final userCredential =
            await FirebaseHelper.registerUserWithEmailPassword(
                email: userInfo.email!, password: userInfo.password!);
        userInfo.update(
            newId: userCredential.user!.uid,
            newDevicesTokens: [currentDeviceToken ?? '']);
        FirebaseHelper.updateUser(displayName: userInfo.name,email: userInfo.email,password: userInfo.password,photoUrl: userInfo.image);
        await FirebaseHelper.addDataToCollection(
            collection: NetworkConstants.usersCollection,
            docId: userCredential.user!.uid,
            data: userInfo.toModel().toJson());
        return Right(userInfo);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<String?> getCurrentDeviceToken() async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentDeviceToken = await FirebaseHelper.getDeviceToken();
        return currentDeviceToken;
      } catch (_) {
        return null;
      }
    } else {
      return null;
    }
  }

  static Future<Either<Failure, u.User>> signInUser({
    required u.User userInfo,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentDeviceToken = await getCurrentDeviceToken();
        final userCredential = await FirebaseHelper.signInUserWithEmailPassword(
            email: userInfo.email!, password: userInfo.password!);
        userInfo.update(
          newId: userCredential.user!.uid,
          newName: userCredential.user?.displayName,
          newDevicesTokens: [currentDeviceToken??''],
        );
        await FirebaseHelper.updateData(
            collection: NetworkConstants.usersCollection,
            docId: userCredential.user!.uid,
            data: userInfo.toModel().toJson());
        return Right(userInfo);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, List<u.User>>> getAllUsers() async {
    if (await ConnectionChecker.isConnected) {
      try {
        final userDocs = await FirebaseHelper.fetchAllDocsData(
          collection: NetworkConstants.usersCollection,
          filterKeyword: AppKeys.idKey,
          filterValue: FirebaseAuth.instance.currentUser!.uid,
        );
        final usersList = userDocs.map<u.User>(
          (userDoc) {
            return UserModel.fromJson(userDoc.data()).toEntity();
          },
        ).toList();
        return Right(usersList);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, String>> getChatId(
      {required String chatUserId}) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentUserId = FirebaseAuth.instance.currentUser!.uid;
        String chatId = chatUserId + currentUserId;
        var isChatExist = await FirebaseHelper.isDocExist(
          collection: NetworkConstants.chatsCollection,
          docId: chatId,
        );
        if (!isChatExist) {
          chatId = currentUserId + chatUserId;
          isChatExist = await FirebaseHelper.isDocExist(
            collection: NetworkConstants.chatsCollection,
            docId: chatId,
          );
        }

        if (!isChatExist) {
          final chatModel =
              ChatModel(id: chatId, messages: List.empty(growable: true));
          await FirebaseHelper.addDataToCollection(
              collection: NetworkConstants.chatsCollection,
              docId: chatId,
              data: chatModel.toJson());
        }
        return Right(chatId);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> sendMessageToUser(
      {required Chat updatedChat}) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final updatedResponse = await FirebaseHelper.updateData(
            collection: NetworkConstants.chatsCollection,
            docId: updatedChat.id,
            data: updatedChat.toModel().toJson());
        return Right(updatedResponse);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> increaseUnreadMessageCounter({
    required String userId,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentUnreadMessagesData =
            await FirebaseHelper.fetchSingleDocDataFromNestedCollection(
          collection1: NetworkConstants.usersCollection,
          collection2: NetworkConstants.unreadMessagesCollection,
          docId2: FirebaseAuth.instance.currentUser?.uid ?? '',
          docId1: userId,
        );

        int currentUnreadMessagesCount = currentUnreadMessagesData != null
            ? currentUnreadMessagesData[AppKeys.unreadMessagesCountKey]
            : 0;

        final increaseUnreadMessagesResult =
            await FirebaseHelper.updateNestedData(
                collection1: NetworkConstants.usersCollection,
                collection2: NetworkConstants.unreadMessagesCollection,
                docId2: FirebaseAuth.instance.currentUser?.uid ?? '',
                docId1: userId,
                data: {
              AppKeys.unreadMessagesCountKey: ++currentUnreadMessagesCount
            });
        return Right(increaseUnreadMessagesResult);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> sendSingleNotification({
    required String messageTitle,
    required String messageBody,
    required Map<String, dynamic> data,
    required String token,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        print('start send notification');
        final sendNotificationResponse =
            await FirebaseHelper.sendNotificationToUser(
                userToken: token,
                title: messageTitle,
                body: messageBody,
                data: data);
        print('send code=${sendNotificationResponse.statusCode}');
        return const Right(null);
      } on http.ClientException catch (e) {
        return Left(Failure(message: e.message));
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } on Exception catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

/*  static Future<Either<Failure, u.User>> registerNewGuestUser() async {
    if (await ConnectionChecker.isConnected) {
      try {
        final userCredential = await FirebaseHelper.registerAnonymousUser();
        final newUserName =
            userCredential.user!.uid.generateGuestUserNameById();
        await FirebaseAuth.instance.currentUser!
            .updateDisplayName(newUserName)
            .timeout(
              NetworkConstants.timeoutDuration,
              onTimeout: () => NetworkConstants.callTimeOutCallback(),
            );
        final currentDeviceToken = await FirebaseHelper.getDeviceToken();
        final newUser = u.User(
            id: userCredential.user!.uid,
            name: newUserName,
            devicesTokens: [currentDeviceToken]);
        await FirebaseHelper.addDataToCollection(
          collection: NetworkConstants.usersCollection,
          docId: userCredential.user!.uid,
          data: newUser.toModel().toJson(),
        );
        return Right(newUser);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } on Exception catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }*/

  static Future<Either<Failure, String>> askUserToEnableNotification() async {
    if (await ConnectionChecker.isConnected) {
      try {
        final notificationRequestMessage =
            await FirebaseHelper.requestPermissionForNotify();
        return Right(notificationRequestMessage);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } on Exception catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> signOutUserInFirebase({required bool isForced,}) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentUserId= FirebaseHelper.getCurrentUserIfAuthenticated()?.uid;
        final logoutResult = await FirebaseHelper.logout();
        if(!isForced){FirebaseHelper.updateData(collection: NetworkConstants.usersCollection, docId: currentUserId??'',data: {
          AppKeys.isOnlineKey : false,
        });}
        return Right(logoutResult);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static bool isCurrentUserAuthenticated() {
    return FirebaseHelper.isUserAuthenticatedExist();
  }

  static User? getCurrentUserFromFirebase() {
    return FirebaseHelper.getCurrentUserIfAuthenticated();
  }

  static Future<Either<Failure, u.User>> removeCurrentDeviceTokenFromUserInfo(
      {required u.User userInfo}) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentDeviceToken = await getCurrentDeviceToken();
        userInfo.devicesTokens!.remove(currentDeviceToken);
        return Right(userInfo);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, User>> linkAnonymousToGoogleAuth() async {
    if (await ConnectionChecker.isConnected) {
      try {
        final googleCredential = await FirebaseHelper.fetchGoogleCredential();
        final googleUserCredential =
            await FirebaseHelper.convertAnonymousUserToPermanent(
                credential: googleCredential);
        final userInfo = googleUserCredential.user;
/*        await FirebaseAuth.instance.currentUser!
            .updateDisplayName(userInfo!.providerData.first.displayName).timeout(NetworkConstants.timeoutDuration,onTimeout: () => NetworkConstants.callTimeOutCallback(),);*/
        await FirebaseHelper.updateData(
            collection: NetworkConstants.usersCollection,
            docId: userInfo!.uid,
            data: {
              AppKeys.nameKey: userInfo.providerData.first.displayName,
              AppKeys.emailKey: userInfo.email,
            });
        return Right(userInfo);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> saveUserInfo({
    required u.User userInfo,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentUser = FirebaseAuth.instance.currentUser;
        await currentUser!.updateDisplayName(userInfo.name).timeout(
              NetworkConstants.timeoutDuration,
              onTimeout: () => NetworkConstants.callTimeOutCallback(),
            );
        final updateResult = await FirebaseHelper.updateData(
            collection: NetworkConstants.usersCollection,
            docId: currentUser.uid,
            data: userInfo.toModel().toJson());
        return Right(updateResult);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> saveUserConnectionStatus({
    required u.User userInfo,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentUser = FirebaseAuth.instance.currentUser;
        final updateResult = await NativeChannelService.updateDocument(
            NetworkConstants.usersCollection,
            currentUser!.uid,
            userInfo.toModel().toJson());
        return Right(updateResult);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } on PlatformException catch (e) {
        return Left(Failure(message: e.code));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, UserModel>> getCurrentUserInfo() async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentUser = FirebaseAuth.instance.currentUser;
        final userDataJson = await FirebaseHelper.fetchSingleDocData(
            collection: NetworkConstants.usersCollection,
            docId: currentUser!.uid);
        if (userDataJson == null) {
          return Left(ServerFailure());
        }
        return Right(UserModel.fromJson(userDataJson));
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, UserModel>> getUserInfo(
      {required String userId}) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final userDataJson = await FirebaseHelper.fetchSingleDocData(
            collection: NetworkConstants.usersCollection, docId: userId);
        if (userDataJson == null) {
          return Left(ServerFailure());
        }
        return Right(UserModel.fromJson(userDataJson));
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> saveUserVersionStatus(
      {required bool isUpgrade}) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final currentUser = FirebaseAuth.instance.currentUser;
        final updateResult = await FirebaseHelper.updateData(
            collection: NetworkConstants.usersCollection,
            docId: currentUser!.uid,
            data: {
              AppKeys.versionUpgradeKey: isUpgrade,
            });
        return Right(updateResult);
      } on FirebaseException catch (e) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, String>> askChatGpt(
      {required String question}) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final chatGpt = ChatGpt(apiKey: NetworkConstants.apiKey);

        final request = ChatCompletionRequest(
          model: NetworkConstants.chatGptModel,
          messages: [Message(role: question, content: question)],
        );

        final result = await chatGpt.createChatCompletion(request).timeout(
              NetworkConstants.timeoutDuration,
              onTimeout: () => NetworkConstants.callTimeOutCallback(),
            );
        return Right(result!.choices!.first.finishReason!);
/*        final response = await DioHelper.postData(
          body: {
            'prompt': question,
            'model': chatGptModel,
            "max_tokens": maxToken,
            "temperature": temperature,
            "top_p": topP,
          },
          endPoint: askQuestionEndpoint,
        );
        print('MyStatusCode=${response.statusCode}');
        print('MyStatusMessage=${response.statusMessage}');
        if (response.statusCode == successStatusCode) {
          var answer = jsonDecode(response.data)['choices'][0]['text'];
          return Right(answer);
        } else {
          return Left(Failure(message: response.statusMessage));
        }*/
      } on DioException catch (ex, _) {
        return Left(Failure(
            message: ex.response!.data[AppKeys.errorKey][AppKeys.typeKey]));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, Chat>> addNewChat({
    required ChatModel chat,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final newChatId = await FirebaseHelper.addDataToCollection(
            collection: NetworkConstants.chatsCollection, data: chat.toJson());
        await FirebaseHelper.updateData(
            collection: NetworkConstants.chatsCollection,
            data: chat.copyWith(newId: newChatId).toModel().toJson(),
            docId: newChatId);
        return Right(chat.copyWith(newId: newChatId));
      } on FirebaseException catch (e, _) {
        return Left(Failure(message: e.getCodeMessage()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> saveChat({
    required ChatModel chat,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final newChatId = await FirebaseHelper.updateData(
          collection: NetworkConstants.chatsCollection,
          data: chat.toJson(),
          docId: chat.id,
        );
        return Right(newChatId);
      } on FirebaseException catch (e, _) {
        return Left(Failure(message: e.getCodeMessage()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> changeChatAnswerLikeStatus({
    required Chat chat,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final newChatId = await FirebaseHelper.updateData(
          collection: NetworkConstants.chatsCollection,
          data: chat.toModel().toJson(),
          docId: chat.id,
        );
        return Right(newChatId);
      } on FirebaseException catch (e, _) {
        return Left(Failure(message: e.getCodeMessage()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> clearReceiverUserUnreadMessageCounter({
    required String uid,
  }) async {
    if (await ConnectionChecker.isConnected) {
      try {
        final clearResult = await FirebaseHelper.clearNestedDoc(
          collection1: NetworkConstants.usersCollection,
          collection2: NetworkConstants.unreadMessagesCollection,
          docId1: FirebaseAuth.instance.currentUser?.uid ?? '',
          docId2: uid,
        );
        return Right(clearResult);
      } on FirebaseException catch (e, _) {
        return Left(Failure(message: e.getCodeMessage()));
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> clearConversations() async {
    if (await ConnectionChecker.isConnected) {
      try {
        await FirebaseHelper.deleteAllCollectionDocs(
          collection: NetworkConstants.chatsCollection,
        );
        return const Right(null);
      } on FirebaseException catch (e, _) {
        return Left(Failure(message: e.getCodeMessage()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  static Future<Either<Failure, void>> deleteSingleChat(
      {required String chatId}) async {
    if (await ConnectionChecker.isConnected) {
      try {
        await FirebaseHelper.deleteSingleCollectionDoc(
            collection: NetworkConstants.chatsCollection, docId: chatId);
        return const Right(null);
      } on FirebaseException catch (e, _) {
        return Left(Failure(message: e.getCodeMessage()));
      }
    } else {
      return Left(OfflineFailure());
    }
  }
}
