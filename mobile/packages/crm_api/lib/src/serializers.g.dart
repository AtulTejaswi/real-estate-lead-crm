// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers =
    (Serializers().toBuilder()
          ..add($Problem.serializer)
          ..add(AcceptInvitationRequest.serializer)
          ..add(AccountDeletionRequest.serializer)
          ..add(ActivityPage.serializer)
          ..add(ActivityResponse.serializer)
          ..add(ActivityResponseTypeEnum.serializer)
          ..add(AgentReportResponse.serializer)
          ..add(AgentReportRow.serializer)
          ..add(AppConfigResponse.serializer)
          ..add(AppConfigResponsePlatformEnum.serializer)
          ..add(AssignLeadRequest.serializer)
          ..add(AttachmentParentType.serializer)
          ..add(AttachmentResponse.serializer)
          ..add(AuditActor.serializer)
          ..add(AuditActorTypeEnum.serializer)
          ..add(AuditEventPage.serializer)
          ..add(AuditEventResponse.serializer)
          ..add(BulkAction.serializer)
          ..add(BulkItemResult.serializer)
          ..add(BulkItemResultStatusEnum.serializer)
          ..add(BulkRequest.serializer)
          ..add(BulkResponse.serializer)
          ..add(ChangePasswordRequest.serializer)
          ..add(ConsentStatus.serializer)
          ..add(ContactLogRequest.serializer)
          ..add(ContactLogRequestChannelEnum.serializer)
          ..add(ConversionCohort.serializer)
          ..add(ConversionResponse.serializer)
          ..add(DashboardResponse.serializer)
          ..add(DashboardResponseNewLeads.serializer)
          ..add(DashboardResponseSiteVisits.serializer)
          ..add(DeactivateUserRequest.serializer)
          ..add(DownloadUrlResponse.serializer)
          ..add(DuplicateCheckRequest.serializer)
          ..add(DuplicateCheckResponse.serializer)
          ..add(DuplicateCheckResponseMatchesInner.serializer)
          ..add(DuplicateCheckResponseMatchesInnerMatchedOnEnum.serializer)
          ..add(ExportCreateRequest.serializer)
          ..add(ExportJobResponse.serializer)
          ..add(ExportJobStatus.serializer)
          ..add(ExportResource.serializer)
          ..add(FieldError.serializer)
          ..add(FollowUpCancelRequest.serializer)
          ..add(FollowUpCompleteRequest.serializer)
          ..add(FollowUpCompleteResponse.serializer)
          ..add(FollowUpCreateRequest.serializer)
          ..add(FollowUpPage.serializer)
          ..add(FollowUpRescheduleRequest.serializer)
          ..add(FollowUpResponse.serializer)
          ..add(FollowUpUpdateRequest.serializer)
          ..add(ForgotPasswordRequest.serializer)
          ..add(ImportCommitRequest.serializer)
          ..add(ImportCommitRequestDuplicateStrategyEnum.serializer)
          ..add(ImportJobResponse.serializer)
          ..add(ImportJobStatus.serializer)
          ..add(ImportMappingRequest.serializer)
          ..add(ImportRowError.serializer)
          ..add(ImportValidateResponse.serializer)
          ..add(ImportValidateResponseDuplicateSampleInner.serializer)
          ..add(
            ImportValidateResponseDuplicateSampleInnerMatchedOnEnum.serializer,
          )
          ..add(LeadCreateRequest.serializer)
          ..add(LeadListItem.serializer)
          ..add(LeadPage.serializer)
          ..add(LeadPriority.serializer)
          ..add(LeadPropertiesPutRequest.serializer)
          ..add(LeadPurpose.serializer)
          ..add(LeadRef.serializer)
          ..add(LeadResponse.serializer)
          ..add(LeadUpdateRequest.serializer)
          ..add(LoginRequest.serializer)
          ..add(LoginResponse.serializer)
          ..add(LogoutRequest.serializer)
          ..add(MeResponse.serializer)
          ..add(MergeLeadRequest.serializer)
          ..add(MergeLeadRequestFieldChoicesEnum.serializer)
          ..add(MfaEnrollRequest.serializer)
          ..add(MfaEnrollRequestActionEnum.serializer)
          ..add(MfaEnrollResponse.serializer)
          ..add(MfaEnrollResponseStatusEnum.serializer)
          ..add(MfaRequiredResponse.serializer)
          ..add(MfaRequiredResponseMfaRequiredEnum.serializer)
          ..add(MfaVerifyRequest.serializer)
          ..add(NamedItemRequest.serializer)
          ..add(NamedItemResponse.serializer)
          ..add(NoteRequest.serializer)
          ..add(NotificationPage.serializer)
          ..add(NotificationResponse.serializer)
          ..add(NotificationResponseTypeEnum.serializer)
          ..add(OrganizationRef.serializer)
          ..add(PageMeta.serializer)
          ..add(Period.serializer)
          ..add(PrivacyRequestCreateRequest.serializer)
          ..add(PrivacyRequestPage.serializer)
          ..add(PrivacyRequestResponse.serializer)
          ..add(PrivacyRequestStatus.serializer)
          ..add(PrivacyRequestType.serializer)
          ..add(PrivacyRequestUpdateRequest.serializer)
          ..add(PropertyPage.serializer)
          ..add(PropertyRequest.serializer)
          ..add(PropertyResponse.serializer)
          ..add(PropertyStatus.serializer)
          ..add(RefreshRequest.serializer)
          ..add(ResetLinkResponse.serializer)
          ..add(ResetPasswordRequest.serializer)
          ..add(RoleCode.serializer)
          ..add(RoundRobinScope.serializer)
          ..add(SavedViewRequest.serializer)
          ..add(SavedViewResource.serializer)
          ..add(SavedViewResponse.serializer)
          ..add(ScanStatus.serializer)
          ..add(ScheduleNextRequest.serializer)
          ..add(SessionResponse.serializer)
          ..add(SettingsPatchRequest.serializer)
          ..add(SettingsResponse.serializer)
          ..add(SiteVisitCreateRequest.serializer)
          ..add(SiteVisitOutcomeRequest.serializer)
          ..add(SiteVisitPage.serializer)
          ..add(SiteVisitResponse.serializer)
          ..add(SiteVisitResponseProperty.serializer)
          ..add(SiteVisitUpdateRequest.serializer)
          ..add(SourceRef.serializer)
          ..add(SourceReportResponse.serializer)
          ..add(SourceReportRow.serializer)
          ..add(StageCategory.serializer)
          ..add(StageChangeRequest.serializer)
          ..add(StageOrderRequest.serializer)
          ..add(StageRef.serializer)
          ..add(StageReportResponse.serializer)
          ..add(StageReportRow.serializer)
          ..add(StageRequest.serializer)
          ..add(StageResponse.serializer)
          ..add(StageUpdateRequest.serializer)
          ..add(TagRef.serializer)
          ..add(TaskStatus.serializer)
          ..add(TaskType.serializer)
          ..add(TeamRequest.serializer)
          ..add(TeamResponse.serializer)
          ..add(TokenResponse.serializer)
          ..add(TokenResponseMfaRequiredEnum.serializer)
          ..add(TokenResponseTokenTypeEnum.serializer)
          ..add(TrendPoint.serializer)
          ..add(TrendResponse.serializer)
          ..add(UpdateMeRequest.serializer)
          ..add(UserInviteRequest.serializer)
          ..add(UserPage.serializer)
          ..add(UserRef.serializer)
          ..add(UserResponse.serializer)
          ..add(UserResponseStatusEnum.serializer)
          ..add(UserUpdateRequest.serializer)
          ..add(ValidationProblem.serializer)
          ..add(VisitOutcome.serializer)
          ..add(VisitStatus.serializer)
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(ActivityResponse)]),
            () => ListBuilder<ActivityResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(AgentReportRow)]),
            () => ListBuilder<AgentReportRow>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(AuditEventResponse),
            ]),
            () => ListBuilder<AuditEventResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(BulkItemResult)]),
            () => ListBuilder<BulkItemResult>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(ConversionCohort)]),
            () => ListBuilder<ConversionCohort>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(DuplicateCheckResponseMatchesInner),
            ]),
            () => ListBuilder<DuplicateCheckResponseMatchesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(FieldError)]),
            () => ListBuilder<FieldError>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(FollowUpResponse)]),
            () => ListBuilder<FollowUpResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(ImportRowError)]),
            () => ListBuilder<ImportRowError>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(ImportValidateResponseDuplicateSampleInner),
            ]),
            () => ListBuilder<ImportValidateResponseDuplicateSampleInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(LeadListItem)]),
            () => ListBuilder<LeadListItem>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(LeadRef)]),
            () => ListBuilder<LeadRef>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(NotificationResponse),
            ]),
            () => ListBuilder<NotificationResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(PrivacyRequestResponse),
            ]),
            () => ListBuilder<PrivacyRequestResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(PropertyResponse)]),
            () => ListBuilder<PropertyResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(SiteVisitResponse),
            ]),
            () => ListBuilder<SiteVisitResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(SourceReportRow)]),
            () => ListBuilder<SourceReportRow>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(StageReportRow)]),
            () => ListBuilder<StageReportRow>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(TagRef)]),
            () => ListBuilder<TagRef>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(TrendPoint)]),
            () => ListBuilder<TrendPoint>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(UserResponse)]),
            () => ListBuilder<UserResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType(MergeLeadRequestFieldChoicesEnum),
            ]),
            () => MapBuilder<String, MergeLeadRequestFieldChoicesEnum>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(JsonObject),
            ]),
            () => MapBuilder<String, JsonObject?>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(JsonObject),
            ]),
            () => MapBuilder<String, JsonObject?>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(JsonObject),
            ]),
            () => MapBuilder<String, JsonObject?>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(JsonObject),
            ]),
            () => MapBuilder<String, JsonObject?>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(JsonObject),
            ]),
            () => MapBuilder<String, JsonObject?>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(String),
            ]),
            () => MapBuilder<String, String?>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(String),
            ]),
            () => MapBuilder<String, String?>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltSet, const [const FullType(String)]),
            () => SetBuilder<String>(),
          ))
        .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
