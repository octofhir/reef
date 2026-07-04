//// Generated FHIR types (Gleam backend).
//// Emitted from a resolved PackageIr — no FHIR resolution here.

import gleam/dynamic.{type Dynamic}
import gleam/option.{type Option}

/// A set of codes that defines what the server is capable of.
pub type Capabilities {
  Capabilities(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Supports automated discovery of OAuth2 endpoints.
pub type OauthUris {
  OauthUris(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// A concept that represents a set of ideas, abstractions, or things in the real world that can be identified with explicit boundaries and meaning and whose properties and behavior follow the same rules. It may be either a single concept or a group of associated concepts, abstractions, or things.
pub type ObjectClass {
  ObjectClass(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_coding: Option(Coding),
  )
}

/// A quality common to all members of an object class. A property may be any feature that humans naturally use to distinguish one individual object from another. It is the human perception of a single quality of an object class in the real world.  It is conceptual and thus has no particular associated means of representation by which the property can be communicated.
pub type ObjectClassProperty {
  ObjectClassProperty(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_coding: Option(Coding),
  )
}

/// Expresses the linkage between the internal codes used for storage and the codes used for exchange.
pub type PermittedValueConceptmap {
  PermittedValueConceptmap(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
  )
}

/// Allows expressing the value set that must be stored internally by the system (as distinct from the base value set which defines values for exchange).
pub type PermittedValueValueset {
  PermittedValueValueset(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
  )
}

/// A financial tool for tracking value accrued for a particular purpose.  In the healthcare field, used to track charges for a patient, cost centers, etc.
pub type Account {
  Account(
    contained: List(Resource),
    coverage: List(BackboneElement),
    description: Option(String),
    extension: List(Extension),
    guarantor: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    owner: Option(Reference),
    part_of: Option(Reference),
    service_period: Option(Period),
    status: Option(String),
    subject: List(Reference),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
  )
}

/// This resource allows for the definition of some activity to be performed, independent of a particular patient, practitioner, or other performance context.
pub type ActivityDefinition {
  ActivityDefinition(
    approval_date: Option(String),
    author: List(ContactDetail),
    body_site: List(CodeableConcept),
    code: Option(CodeableConcept),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    do_not_perform: Option(Bool),
    dosage: List(Dosage),
    dynamic_value: List(BackboneElement),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    intent: Option(String),
    jurisdiction: List(CodeableConcept),
    kind: Option(String),
    language: Option(String),
    last_review_date: Option(String),
    library: List(String),
    location: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    observation_requirement: List(Reference),
    observation_result_requirement: List(Reference),
    participant: List(BackboneElement),
    priority: Option(String),
    product_codeable_concept: Option(CodeableConcept),
    product_reference: Option(Reference),
    profile: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    quantity: Option(Quantity),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    specimen_requirement: List(Reference),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    timing_age: Option(Age),
    timing_date_time: Option(String),
    timing_duration: Option(Duration),
    timing_period: Option(Period),
    timing_range: Option(Range),
    timing_timing: Option(Timing),
    title: Option(String),
    topic: List(CodeableConcept),
    transform: Option(String),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Base StructureDefinition for Address Type: An address expressed using postal conventions (as opposed to GPS or other location definition formats).  This data type may be used to convey addresses for use in delivering mail as well as for visiting locations which might not be valid for mail delivery.  There are a variety of postal address formats defined around the world.
pub type Address {
  Address(
    city: Option(String),
    country: Option(String),
    district: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    line: List(String),
    period: Option(Period),
    postal_code: Option(String),
    state: Option(String),
    text: Option(String),
    type_: Option(String),
    use_: Option(String),
  )
}

/// Actual or  potential/avoided event causing unintended physical injury resulting from or contributed to by medical care, a research study or other healthcare setting factors that requires additional monitoring, treatment, or hospitalization, or that results in death.
pub type AdverseEvent {
  AdverseEvent(
    actuality: Option(String),
    category: List(CodeableConcept),
    contained: List(Resource),
    contributor: List(Reference),
    date: Option(String),
    detected: Option(String),
    encounter: Option(Reference),
    event: Option(CodeableConcept),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    location: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    outcome: Option(CodeableConcept),
    recorded_date: Option(String),
    recorder: Option(Reference),
    reference_document: List(Reference),
    resulting_condition: List(Reference),
    seriousness: Option(CodeableConcept),
    severity: Option(CodeableConcept),
    study: List(Reference),
    subject: Option(Reference),
    subject_medical_history: List(Reference),
    suspect_entity: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for Age Type: A duration of time during which an organism (or a process) has existed.
pub type Age {
  Age(
    code: Option(String),
    comparator: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    system: Option(String),
    unit: Option(String),
    value: Option(Float),
  )
}

/// Risk of harmful or undesirable, physiological response which is unique to an individual and associated with exposure to a substance.
pub type AllergyIntolerance {
  AllergyIntolerance(
    asserter: Option(Reference),
    category: List(String),
    clinical_status: Option(CodeableConcept),
    code: Option(CodeableConcept),
    contained: List(Resource),
    criticality: Option(String),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    last_occurrence: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    onset_age: Option(Age),
    onset_date_time: Option(String),
    onset_period: Option(Period),
    onset_range: Option(Range),
    onset_string: Option(String),
    patient: Option(Reference),
    reaction: List(BackboneElement),
    recorded_date: Option(String),
    recorder: Option(Reference),
    text: Option(Narrative),
    type_: Option(String),
    verification_status: Option(CodeableConcept),
  )
}

/// Base StructureDefinition for Annotation Type: A  text note which also  contains information about who made the statement and when.
pub type Annotation {
  Annotation(
    author_reference: Option(Reference),
    author_string: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    text: Option(String),
    time: Option(String),
  )
}

/// A booking of a healthcare event among patient(s), practitioner(s), related person(s) and/or device(s) for a specific date/time. This may result in one or more Encounter(s).
pub type Appointment {
  Appointment(
    appointment_type: Option(CodeableConcept),
    based_on: List(Reference),
    cancelation_reason: Option(CodeableConcept),
    comment: Option(String),
    contained: List(Resource),
    created: Option(String),
    description: Option(String),
    end: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    minutes_duration: Option(Int),
    modifier_extension: List(Extension),
    participant: List(BackboneElement),
    patient_instruction: Option(String),
    priority: Option(Int),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    requested_period: List(Period),
    service_category: List(CodeableConcept),
    service_type: List(CodeableConcept),
    slot: List(Reference),
    specialty: List(CodeableConcept),
    start: Option(String),
    status: Option(String),
    supporting_information: List(Reference),
    text: Option(Narrative),
  )
}

/// A reply to an appointment request for a patient and/or practitioner(s), such as a confirmation or rejection.
pub type AppointmentResponse {
  AppointmentResponse(
    actor: Option(Reference),
    appointment: Option(Reference),
    comment: Option(String),
    contained: List(Resource),
    end: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    participant_status: Option(String),
    participant_type: List(CodeableConcept),
    start: Option(String),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for Attachment Type: For referring to data content defined in other formats.
pub type Attachment {
  Attachment(
    content_type: Option(String),
    creation: Option(String),
    data: Option(String),
    extension: List(Extension),
    hash: Option(String),
    id: Option(Dynamic),
    language: Option(String),
    size: Option(Int),
    title: Option(String),
    url: Option(String),
  )
}

/// A record of an event made for purposes of maintaining a security log. Typical uses include detection of intrusion attempts and monitoring for inappropriate usage.
pub type AuditEvent {
  AuditEvent(
    action: Option(String),
    agent: List(BackboneElement),
    contained: List(Resource),
    entity: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    outcome: Option(String),
    outcome_desc: Option(String),
    period: Option(Period),
    purpose_of_event: List(CodeableConcept),
    recorded: Option(String),
    source: Option(BackboneElement),
    subtype: List(Coding),
    text: Option(Narrative),
    type_: Option(Coding),
  )
}

/// Base StructureDefinition for BackboneElement Type: Base definition for all elements that are defined inside a resource - but not those in a data type.
pub type BackboneElement {
  BackboneElement(
    extension: List(Extension),
    id: Option(Dynamic),
    modifier_extension: List(Extension),
  )
}

/// Basic is used for handling concepts not yet defined in FHIR, narrative-only resources that don't map to an existing resource, and custom resources not appropriate for inclusion in the FHIR specification.
pub type Basic {
  Basic(
    author: Option(Reference),
    code: Option(CodeableConcept),
    contained: List(Resource),
    created: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// A resource that represents the data of a single raw artifact as digital content accessible in its native format.  A Binary resource can contain any content, whether text, image, pdf, zip archive, etc.
pub type Binary {
  Binary(
    content_type: Option(String),
    data: Option(String),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    security_context: Option(Reference),
  )
}

/// A material substance originating from a biological entity intended to be transplanted or infused
/// into another (possibly the same) biological entity.
pub type BiologicallyDerivedProduct {
  BiologicallyDerivedProduct(
    collection: Option(BackboneElement),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    manipulation: Option(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    parent: List(Reference),
    processing: List(BackboneElement),
    product_category: Option(String),
    product_code: Option(CodeableConcept),
    quantity: Option(Int),
    request: List(Reference),
    status: Option(String),
    storage: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// Record details about an anatomical structure.  This resource may be used when a coded concept does not provide the necessary detail needed for the use case.
pub type BodyStructure {
  BodyStructure(
    active: Option(Bool),
    contained: List(Resource),
    description: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    image: List(Attachment),
    implicit_rules: Option(String),
    language: Option(String),
    location: Option(CodeableConcept),
    location_qualifier: List(CodeableConcept),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    morphology: Option(CodeableConcept),
    patient: Option(Reference),
    text: Option(Narrative),
  )
}

/// A container for a collection of resources.
pub type Bundle {
  Bundle(
    entry: List(BackboneElement),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    link: List(BackboneElement),
    meta: Option(Meta),
    signature: Option(Signature),
    timestamp: Option(String),
    total: Option(Int),
    type_: Option(String),
  )
}

/// A Capability Statement documents a set of capabilities (behaviors) of a FHIR Server for a particular version of FHIR that may be used as a statement of actual server functionality or a statement of required or desired server implementation.
pub type CapabilityStatement {
  CapabilityStatement(
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    document: List(BackboneElement),
    experimental: Option(Bool),
    extension: List(Extension),
    fhir_version: Option(String),
    format: List(String),
    id: Option(Dynamic),
    implementation: Option(BackboneElement),
    implementation_guide: List(String),
    implicit_rules: Option(String),
    imports: List(String),
    instantiates: List(String),
    jurisdiction: List(CodeableConcept),
    kind: Option(String),
    language: Option(String),
    messaging: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    patch_format: List(String),
    publisher: Option(String),
    purpose: Option(String),
    rest: List(BackboneElement),
    software: Option(BackboneElement),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Describes the intention of how one or more practitioners intend to deliver care for a particular patient, group or community for a period of time, possibly limited to care for a specific condition or set of conditions.
pub type CarePlan {
  CarePlan(
    activity: List(BackboneElement),
    addresses: List(Reference),
    author: Option(Reference),
    based_on: List(Reference),
    care_team: List(Reference),
    category: List(CodeableConcept),
    contained: List(Resource),
    contributor: List(Reference),
    created: Option(String),
    description: Option(String),
    encounter: Option(Reference),
    extension: List(Extension),
    goal: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    intent: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    period: Option(Period),
    replaces: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    supporting_info: List(Reference),
    text: Option(Narrative),
    title: Option(String),
  )
}

/// The Care Team includes all the people and organizations who plan to participate in the coordination and delivery of care for a patient.
pub type CareTeam {
  CareTeam(
    category: List(CodeableConcept),
    contained: List(Resource),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    managing_organization: List(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    note: List(Annotation),
    participant: List(BackboneElement),
    period: Option(Period),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    telecom: List(ContactPoint),
    text: Option(Narrative),
  )
}

/// Catalog entries are wrappers that contextualize items included in a catalog.
pub type CatalogEntry {
  CatalogEntry(
    additional_characteristic: List(CodeableConcept),
    additional_classification: List(CodeableConcept),
    additional_identifier: List(Identifier),
    classification: List(CodeableConcept),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    last_updated: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    orderable: Option(Bool),
    referenced_item: Option(Reference),
    related_entry: List(BackboneElement),
    status: Option(String),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
    valid_to: Option(String),
    validity_period: Option(Period),
  )
}

/// The resource ChargeItem describes the provision of healthcare provider products for a certain patient, therefore referring not only to the product, but containing in addition details of the provision, like date, time, amounts and participating organizations and persons. Main Usage of the ChargeItem is to enable the billing process and internal cost allocation.
pub type ChargeItem {
  ChargeItem(
    account: List(Reference),
    bodysite: List(CodeableConcept),
    code: Option(CodeableConcept),
    contained: List(Resource),
    context: Option(Reference),
    cost_center: Option(Reference),
    definition_canonical: List(String),
    definition_uri: List(String),
    entered_date: Option(String),
    enterer: Option(Reference),
    extension: List(Extension),
    factor_override: Option(Float),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    occurrence_timing: Option(Timing),
    override_reason: Option(String),
    part_of: List(Reference),
    performer: List(BackboneElement),
    performing_organization: Option(Reference),
    price_override: Option(Money),
    product_codeable_concept: Option(CodeableConcept),
    product_reference: Option(Reference),
    quantity: Option(Quantity),
    reason: List(CodeableConcept),
    requesting_organization: Option(Reference),
    service: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    supporting_information: List(Reference),
    text: Option(Narrative),
  )
}

/// The ChargeItemDefinition resource provides the properties that apply to the (billing) codes necessary to calculate costs and prices. The properties may differ largely depending on type and realm, therefore this resource gives only a rough structure and requires profiling for each type of billing code system.
pub type ChargeItemDefinition {
  ChargeItemDefinition(
    applicability: List(BackboneElement),
    approval_date: Option(String),
    code: Option(CodeableConcept),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    derived_from_uri: List(String),
    description: Option(String),
    effective_period: Option(Period),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instance: List(Reference),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    part_of: List(String),
    property_group: List(BackboneElement),
    publisher: Option(String),
    replaces: List(String),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// A provider issued list of professional services and products which have been provided, or are to be provided, to a patient which is sent to an insurer for reimbursement.
pub type Claim {
  Claim(
    accident: Option(BackboneElement),
    billable_period: Option(Period),
    care_team: List(BackboneElement),
    contained: List(Resource),
    created: Option(String),
    diagnosis: List(BackboneElement),
    enterer: Option(Reference),
    extension: List(Extension),
    facility: Option(Reference),
    funds_reserve: Option(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    insurance: List(BackboneElement),
    insurer: Option(Reference),
    item: List(BackboneElement),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    original_prescription: Option(Reference),
    patient: Option(Reference),
    payee: Option(BackboneElement),
    prescription: Option(Reference),
    priority: Option(CodeableConcept),
    procedure: List(BackboneElement),
    provider: Option(Reference),
    referral: Option(Reference),
    related: List(BackboneElement),
    status: Option(String),
    sub_type: Option(CodeableConcept),
    supporting_info: List(BackboneElement),
    text: Option(Narrative),
    total: Option(Money),
    type_: Option(CodeableConcept),
    use_: Option(String),
  )
}

/// This resource provides the adjudication details from the processing of a Claim resource.
pub type ClaimResponse {
  ClaimResponse(
    add_item: List(BackboneElement),
    adjudication: List(Dynamic),
    communication_request: List(Reference),
    contained: List(Resource),
    created: Option(String),
    disposition: Option(String),
    error: List(BackboneElement),
    extension: List(Extension),
    form: Option(Attachment),
    form_code: Option(CodeableConcept),
    funds_reserve: Option(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    insurance: List(BackboneElement),
    insurer: Option(Reference),
    item: List(BackboneElement),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    outcome: Option(String),
    patient: Option(Reference),
    payee_type: Option(CodeableConcept),
    payment: Option(BackboneElement),
    pre_auth_period: Option(Period),
    pre_auth_ref: Option(String),
    process_note: List(BackboneElement),
    request: Option(Reference),
    requestor: Option(Reference),
    status: Option(String),
    sub_type: Option(CodeableConcept),
    text: Option(Narrative),
    total: List(BackboneElement),
    type_: Option(CodeableConcept),
    use_: Option(String),
  )
}

/// A record of a clinical assessment performed to determine what problem(s) may affect the patient and before planning the treatments or management strategies that are best to manage a patient's condition. Assessments are often 1:1 with a clinical consultation / encounter,  but this varies greatly depending on the clinical workflow. This resource is called "ClinicalImpression" rather than "ClinicalAssessment" to avoid confusion with the recording of assessment tools such as Apgar score.
pub type ClinicalImpression {
  ClinicalImpression(
    assessor: Option(Reference),
    code: Option(CodeableConcept),
    contained: List(Resource),
    date: Option(String),
    description: Option(String),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    finding: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    investigation: List(BackboneElement),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    previous: Option(Reference),
    problem: List(Reference),
    prognosis_codeable_concept: List(CodeableConcept),
    prognosis_reference: List(Reference),
    protocol: List(String),
    status: Option(String),
    status_reason: Option(CodeableConcept),
    subject: Option(Reference),
    summary: Option(String),
    supporting_info: List(Reference),
    text: Option(Narrative),
  )
}

/// The CodeSystem resource is used to declare the existence of and describe a code system or code system supplement and its key properties, and optionally define a part or all of its content.
pub type CodeSystem {
  CodeSystem(
    case_sensitive: Option(Bool),
    compositional: Option(Bool),
    concept: List(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    content: Option(String),
    copyright: Option(String),
    count: Option(Int),
    date: Option(String),
    description: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    filter: List(BackboneElement),
    hierarchy_meaning: Option(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    property: List(BackboneElement),
    publisher: Option(String),
    purpose: Option(String),
    status: Option(String),
    supplements: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    value_set: Option(String),
    version: Option(String),
    version_needed: Option(Bool),
  )
}

/// Base StructureDefinition for CodeableConcept Type: A concept that may be defined by a formal reference to a terminology or ontology or may be provided by text.
pub type CodeableConcept {
  CodeableConcept(
    coding: List(Coding),
    extension: List(Extension),
    id: Option(Dynamic),
    text: Option(String),
  )
}

/// Base StructureDefinition for Coding Type: A reference to a code defined by a terminology system.
pub type Coding {
  Coding(
    code: Option(String),
    display: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    system: Option(String),
    user_selected: Option(Bool),
    version: Option(String),
  )
}

/// An occurrence of information being transmitted; e.g. an alert that was sent to a responsible provider, a public health agency that was notified about a reportable condition.
pub type Communication {
  Communication(
    about: List(Reference),
    based_on: List(Reference),
    category: List(CodeableConcept),
    contained: List(Resource),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    in_response_to: List(Reference),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    language: Option(String),
    medium: List(CodeableConcept),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    payload: List(BackboneElement),
    priority: Option(String),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    received: Option(String),
    recipient: List(Reference),
    sender: Option(Reference),
    sent: Option(String),
    status: Option(String),
    status_reason: Option(CodeableConcept),
    subject: Option(Reference),
    text: Option(Narrative),
    topic: Option(CodeableConcept),
  )
}

/// A request to convey information; e.g. the CDS system proposes that an alert be sent to a responsible provider, the CDS system proposes that the public health agency be notified about a reportable condition.
pub type CommunicationRequest {
  CommunicationRequest(
    about: List(Reference),
    authored_on: Option(String),
    based_on: List(Reference),
    category: List(CodeableConcept),
    contained: List(Resource),
    do_not_perform: Option(Bool),
    encounter: Option(Reference),
    extension: List(Extension),
    group_identifier: Option(Identifier),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    medium: List(CodeableConcept),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    payload: List(BackboneElement),
    priority: Option(String),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    recipient: List(Reference),
    replaces: List(Reference),
    requester: Option(Reference),
    sender: Option(Reference),
    status: Option(String),
    status_reason: Option(CodeableConcept),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// A compartment definition that defines how resources are accessed on a server.
pub type CompartmentDefinition {
  CompartmentDefinition(
    code: Option(String),
    contact: List(ContactDetail),
    contained: List(Resource),
    date: Option(String),
    description: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    resource: List(BackboneElement),
    search: Option(Bool),
    status: Option(String),
    text: Option(Narrative),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// A set of healthcare-related information that is assembled together into a single logical package that provides a single coherent statement of meaning, establishes its own context and that has clinical attestation with regard to who is making the statement. A Composition defines the structure and narrative content necessary for a document. However, a Composition alone does not constitute a document. Rather, the Composition must be the first entry in a Bundle where Bundle.type=document, and any other resources referenced from Composition must be included as subsequent entries in the Bundle (for example Patient, Practitioner, Encounter, etc.).
pub type Composition {
  Composition(
    attester: List(BackboneElement),
    author: List(Reference),
    category: List(CodeableConcept),
    confidentiality: Option(String),
    contained: List(Resource),
    custodian: Option(Reference),
    date: Option(String),
    encounter: Option(Reference),
    event: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    relates_to: List(BackboneElement),
    section: List(BackboneElement),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    title: Option(String),
    type_: Option(CodeableConcept),
  )
}

/// A statement of relationships from one set of concepts to one or more other concepts - either concepts in code systems, or data element/data element concepts, or classes in class models.
pub type ConceptMap {
  ConceptMap(
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    group: List(BackboneElement),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    source_canonical: Option(String),
    source_uri: Option(String),
    status: Option(String),
    target_canonical: Option(String),
    target_uri: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// A clinical condition, problem, diagnosis, or other event, situation, issue, or clinical concept that has risen to a level of concern.
pub type Condition {
  Condition(
    abatement_age: Option(Age),
    abatement_date_time: Option(String),
    abatement_period: Option(Period),
    abatement_range: Option(Range),
    abatement_string: Option(String),
    asserter: Option(Reference),
    body_site: List(CodeableConcept),
    category: List(CodeableConcept),
    clinical_status: Option(CodeableConcept),
    code: Option(CodeableConcept),
    contained: List(Resource),
    encounter: Option(Reference),
    evidence: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    onset_age: Option(Age),
    onset_date_time: Option(String),
    onset_period: Option(Period),
    onset_range: Option(Range),
    onset_string: Option(String),
    recorded_date: Option(String),
    recorder: Option(Reference),
    severity: Option(CodeableConcept),
    stage: List(BackboneElement),
    subject: Option(Reference),
    text: Option(Narrative),
    verification_status: Option(CodeableConcept),
  )
}

/// A record of a healthcare consumer’s  choices, which permits or denies identified recipient(s) or recipient role(s) to perform one or more actions within a given policy context, for specific purposes and periods of time.
pub type Consent {
  Consent(
    category: List(CodeableConcept),
    contained: List(Resource),
    date_time: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    organization: List(Reference),
    patient: Option(Reference),
    performer: List(Reference),
    policy: List(BackboneElement),
    policy_rule: Option(CodeableConcept),
    provision: Option(BackboneElement),
    scope: Option(CodeableConcept),
    source_attachment: Option(Attachment),
    source_reference: Option(Reference),
    status: Option(String),
    text: Option(Narrative),
    verification: List(BackboneElement),
  )
}

/// Base StructureDefinition for ContactDetail Type: Specifies contact information for a person or organization.
pub type ContactDetail {
  ContactDetail(
    extension: List(Extension),
    id: Option(Dynamic),
    name: Option(String),
    telecom: List(ContactPoint),
  )
}

/// Base StructureDefinition for ContactPoint Type: Details for all kinds of technology mediated contact points for a person or organization, including telephone, email, etc.
pub type ContactPoint {
  ContactPoint(
    extension: List(Extension),
    id: Option(Dynamic),
    period: Option(Period),
    rank: Option(Int),
    system: Option(String),
    use_: Option(String),
    value: Option(String),
  )
}

/// Legally enforceable, formally recorded unilateral or bilateral directive i.e., a policy or agreement.
pub type Contract {
  Contract(
    alias: List(String),
    applies: Option(Period),
    author: Option(Reference),
    authority: List(Reference),
    contained: List(Resource),
    content_definition: Option(BackboneElement),
    content_derivative: Option(CodeableConcept),
    domain: List(Reference),
    expiration_type: Option(CodeableConcept),
    extension: List(Extension),
    friendly: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: Option(Reference),
    instantiates_uri: Option(String),
    issued: Option(String),
    language: Option(String),
    legal: List(BackboneElement),
    legal_state: Option(CodeableConcept),
    legally_binding_attachment: Option(Attachment),
    legally_binding_reference: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    relevant_history: List(Reference),
    rule: List(BackboneElement),
    scope: Option(CodeableConcept),
    signer: List(BackboneElement),
    site: List(Reference),
    status: Option(String),
    sub_type: List(CodeableConcept),
    subject: List(Reference),
    subtitle: Option(String),
    supporting_info: List(Reference),
    term: List(BackboneElement),
    text: Option(Narrative),
    title: Option(String),
    topic_codeable_concept: Option(CodeableConcept),
    topic_reference: Option(Reference),
    type_: Option(CodeableConcept),
    url: Option(String),
    version: Option(String),
  )
}

/// Base StructureDefinition for Contributor Type: A contributor to the content of a knowledge asset, including authors, editors, reviewers, and endorsers.
pub type Contributor {
  Contributor(
    contact: List(ContactDetail),
    extension: List(Extension),
    id: Option(Dynamic),
    name: Option(String),
    type_: Option(String),
  )
}

/// Base StructureDefinition for Count Type: A measured amount (or an amount that can potentially be measured). Note that measured amounts include amounts that are not precisely quantified, including amounts involving arbitrary units and floating currencies.
pub type Count {
  Count(
    code: Option(String),
    comparator: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    system: Option(String),
    unit: Option(String),
    value: Option(Float),
  )
}

/// Financial instrument which may be used to reimburse or pay for health care products and services. Includes both insurance and self-payment.
pub type Coverage {
  Coverage(
    beneficiary: Option(Reference),
    class: List(BackboneElement),
    contained: List(Resource),
    contract: List(Reference),
    cost_to_beneficiary: List(BackboneElement),
    dependent: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    network: Option(String),
    order: Option(Int),
    payor: List(Reference),
    period: Option(Period),
    policy_holder: Option(Reference),
    relationship: Option(CodeableConcept),
    status: Option(String),
    subrogation: Option(Bool),
    subscriber: Option(Reference),
    subscriber_id: Option(String),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
  )
}

/// The CoverageEligibilityRequest provides patient and insurance coverage information to an insurer for them to respond, in the form of an CoverageEligibilityResponse, with information regarding whether the stated coverage is valid and in-force and optionally to provide the insurance details of the policy.
pub type CoverageEligibilityRequest {
  CoverageEligibilityRequest(
    contained: List(Resource),
    created: Option(String),
    enterer: Option(Reference),
    extension: List(Extension),
    facility: Option(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    insurance: List(BackboneElement),
    insurer: Option(Reference),
    item: List(BackboneElement),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    patient: Option(Reference),
    priority: Option(CodeableConcept),
    provider: Option(Reference),
    purpose: List(String),
    serviced_date: Option(String),
    serviced_period: Option(Period),
    status: Option(String),
    supporting_info: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// This resource provides eligibility and plan details from the processing of an CoverageEligibilityRequest resource.
pub type CoverageEligibilityResponse {
  CoverageEligibilityResponse(
    contained: List(Resource),
    created: Option(String),
    disposition: Option(String),
    error: List(BackboneElement),
    extension: List(Extension),
    form: Option(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    insurance: List(BackboneElement),
    insurer: Option(Reference),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    outcome: Option(String),
    patient: Option(Reference),
    pre_auth_ref: Option(String),
    purpose: List(String),
    request: Option(Reference),
    requestor: Option(Reference),
    serviced_date: Option(String),
    serviced_period: Option(Period),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for DataRequirement Type: Describes a required data item for evaluation in terms of the type of data, and optional code or date-based filters of the data.
pub type DataRequirement {
  DataRequirement(
    code_filter: List(Element),
    date_filter: List(Element),
    extension: List(Extension),
    id: Option(Dynamic),
    limit: Option(Int),
    must_support: List(String),
    profile: List(String),
    sort: List(Element),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    type_: Option(String),
  )
}

/// Logical Model: A pattern to be followed by resources that represent a specific proposal, plan and/or order for some sort of action or service.
pub type Definition {
  Definition(
    approval_date: Option(String),
    contact: List(ContactDetail),
    copyright: Option(String),
    date: Option(String),
    derived_from_canonical: List(String),
    derived_from_uri: List(String),
    description: Option(String),
    effective_period: Option(Period),
    experimental: Option(Bool),
    identifier: Option(Identifier),
    jurisdiction: List(CodeableConcept),
    last_review_date: Option(String),
    part_of: List(String),
    performer_type: Option(CodeableConcept),
    publisher: Option(Reference),
    purpose: Option(String),
    replaces: List(String),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Indicates an actual or potential clinical issue with or between one or more active or proposed clinical actions for a patient; e.g. Drug-drug interaction, Ineffective treatment frequency, Procedure-condition conflict, etc.
pub type DetectedIssue {
  DetectedIssue(
    author: Option(Reference),
    code: Option(CodeableConcept),
    contained: List(Resource),
    detail: Option(String),
    evidence: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    identified_date_time: Option(String),
    identified_period: Option(Period),
    identifier: List(Identifier),
    implicated: List(Reference),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    mitigation: List(BackboneElement),
    modifier_extension: List(Extension),
    patient: Option(Reference),
    reference: Option(String),
    severity: Option(String),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// A type of a manufactured item that is used in the provision of healthcare without being substantially changed through that activity. The device may be a medical or non-medical device.
pub type Device {
  Device(
    contact: List(ContactPoint),
    contained: List(Resource),
    definition: Option(Reference),
    device_name: List(BackboneElement),
    distinct_identifier: Option(String),
    expiration_date: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    location: Option(Reference),
    lot_number: Option(String),
    manufacture_date: Option(String),
    manufacturer: Option(String),
    meta: Option(Meta),
    model_number: Option(String),
    modifier_extension: List(Extension),
    note: List(Annotation),
    owner: Option(Reference),
    parent: Option(Reference),
    part_number: Option(String),
    patient: Option(Reference),
    property: List(BackboneElement),
    safety: List(CodeableConcept),
    serial_number: Option(String),
    specialization: List(BackboneElement),
    status: Option(String),
    status_reason: List(CodeableConcept),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
    udi_carrier: List(BackboneElement),
    url: Option(String),
    version: List(BackboneElement),
  )
}

/// The characteristics, operational status and capabilities of a medical-related component of a medical device.
pub type DeviceDefinition {
  DeviceDefinition(
    capability: List(BackboneElement),
    contact: List(ContactPoint),
    contained: List(Resource),
    device_name: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    language_code: List(CodeableConcept),
    manufacturer_reference: Option(Reference),
    manufacturer_string: Option(String),
    material: List(BackboneElement),
    meta: Option(Meta),
    model_number: Option(String),
    modifier_extension: List(Extension),
    note: List(Annotation),
    online_information: Option(String),
    owner: Option(Reference),
    parent_device: Option(Reference),
    physical_characteristics: Option(ProdCharacteristic),
    property: List(BackboneElement),
    quantity: Option(Quantity),
    safety: List(CodeableConcept),
    shelf_life_storage: List(ProductShelfLife),
    specialization: List(BackboneElement),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
    udi_device_identifier: List(BackboneElement),
    url: Option(String),
    version: List(String),
  )
}

/// Describes a measurement, calculation or setting capability of a medical device.
pub type DeviceMetric {
  DeviceMetric(
    calibration: List(BackboneElement),
    category: Option(String),
    color: Option(String),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    measurement_period: Option(Timing),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    operational_status: Option(String),
    parent: Option(Reference),
    source: Option(Reference),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
    unit: Option(CodeableConcept),
  )
}

/// Represents a request for a patient to employ a medical device. The device may be an implantable device, or an external assistive device, such as a walker.
pub type DeviceRequest {
  DeviceRequest(
    authored_on: Option(String),
    based_on: List(Reference),
    code_codeable_concept: Option(CodeableConcept),
    code_reference: Option(Reference),
    contained: List(Resource),
    encounter: Option(Reference),
    extension: List(Extension),
    group_identifier: Option(Identifier),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    insurance: List(Reference),
    intent: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    occurrence_timing: Option(Timing),
    parameter: List(BackboneElement),
    performer: Option(Reference),
    performer_type: Option(CodeableConcept),
    prior_request: List(Reference),
    priority: Option(String),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    relevant_history: List(Reference),
    requester: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    supporting_info: List(Reference),
    text: Option(Narrative),
  )
}

/// A record of a device being used by a patient where the record is the result of a report from the patient or another clinician.
pub type DeviceUseStatement {
  DeviceUseStatement(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    contained: List(Resource),
    derived_from: List(Reference),
    device: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    recorded_on: Option(String),
    source: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    timing_date_time: Option(String),
    timing_period: Option(Period),
    timing_timing: Option(Timing),
  )
}

/// The findings and interpretation of diagnostic  tests performed on patients, groups of patients, devices, and locations, and/or specimens derived from these. The report includes clinical context such as requesting and provider information, and some mix of atomic results, images, textual and coded interpretations, and formatted representation of diagnostic reports.
pub type DiagnosticReport {
  DiagnosticReport(
    based_on: List(Reference),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    conclusion: Option(String),
    conclusion_code: List(CodeableConcept),
    contained: List(Resource),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    imaging_study: List(Reference),
    implicit_rules: Option(String),
    issued: Option(String),
    language: Option(String),
    media: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    performer: List(Reference),
    presented_form: List(Attachment),
    result: List(Reference),
    results_interpreter: List(Reference),
    specimen: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// Knowledge-based comments on the effect of the sequence on patient's condition/medication reaction.
pub type Analysis {
  Analysis(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Used to denote condition context for genetic testing, which may influence reported variants and interpretation for large genomic testing panels e.g. lung cancer or familial breast cancer.
pub type AssessedCondition {
  AssessedCondition(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Significant health events and conditions for a person related to the patient relevant in the context of care for the patient.
pub type FamilyMemberHistory {
  FamilyMemberHistory(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Additional bibliographic reference information about genetics, medications, clinical trials, etc. associated with knowledge-based information on genetics/genetic condition.
pub type References {
  References(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Base StructureDefinition for Distance Type: A length - a value with a unit that is a physical distance.
pub type Distance {
  Distance(
    code: Option(String),
    comparator: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    system: Option(String),
    unit: Option(String),
    value: Option(Float),
  )
}

/// A collection of documents compiled for a purpose together with metadata that applies to the collection.
pub type DocumentManifest {
  DocumentManifest(
    author: List(Reference),
    contained: List(Resource),
    content: List(Reference),
    created: Option(String),
    description: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    master_identifier: Option(Identifier),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    recipient: List(Reference),
    related: List(BackboneElement),
    source: Option(String),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
  )
}

/// A reference to a document of any kind for any purpose. Provides metadata about the document so that the document can be discovered and managed. The scope of a document is any seralized object with a mime-type, so includes formal patient centric documents (CDA), cliical notes, scanned paper, and non-patient specific documents like policy text.
pub type DocumentReference {
  DocumentReference(
    authenticator: Option(Reference),
    author: List(Reference),
    category: List(CodeableConcept),
    contained: List(Resource),
    content: List(BackboneElement),
    context: Option(BackboneElement),
    custodian: Option(Reference),
    date: Option(String),
    description: Option(String),
    doc_status: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    master_identifier: Option(Identifier),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    relates_to: List(BackboneElement),
    security_label: List(CodeableConcept),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
  )
}

/// A resource that includes narrative, extensions, and contained resources.
pub type DomainResource {
  DomainResource(
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for Dosage Type: Indicates how the medication is/was taken or should be taken by the patient.
pub type Dosage {
  Dosage(
    additional_instruction: List(CodeableConcept),
    as_needed_boolean: Option(Bool),
    as_needed_codeable_concept: Option(CodeableConcept),
    dose_and_rate: List(Element),
    extension: List(Extension),
    id: Option(Dynamic),
    max_dose_per_administration: Option(Quantity),
    max_dose_per_lifetime: Option(Quantity),
    max_dose_per_period: Option(Ratio),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    patient_instruction: Option(String),
    route: Option(CodeableConcept),
    sequence: Option(Int),
    site: Option(CodeableConcept),
    text: Option(String),
    timing: Option(Timing),
  )
}

/// Base StructureDefinition for Duration Type: A length of time.
pub type Duration {
  Duration(
    code: Option(String),
    comparator: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    system: Option(String),
    unit: Option(String),
    value: Option(Float),
  )
}

/// The EffectEvidenceSynthesis resource describes the difference in an outcome between exposures states in a population where the effect estimate is derived from a combination of research studies.
pub type EffectEvidenceSynthesis {
  EffectEvidenceSynthesis(
    approval_date: Option(String),
    author: List(ContactDetail),
    certainty: List(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effect_estimate: List(BackboneElement),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    exposure: Option(Reference),
    exposure_alternative: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    note: List(Annotation),
    outcome: Option(Reference),
    population: Option(Reference),
    publisher: Option(String),
    related_artifact: List(RelatedArtifact),
    results_by_exposure: List(BackboneElement),
    reviewer: List(ContactDetail),
    sample_size: Option(BackboneElement),
    status: Option(String),
    study_type: Option(CodeableConcept),
    synthesis_type: Option(CodeableConcept),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Base StructureDefinition for Element Type: Base definition for all elements in a resource.
pub type Element {
  Element(extension: List(Extension), id: Option(Dynamic))
}

/// Base StructureDefinition for ElementDefinition Type: Captures constraints on each element within the resource, profile, or extension.
pub type ElementDefinition {
  ElementDefinition(
    alias: List(String),
    base: Option(Element),
    binding: Option(Element),
    code: List(Coding),
    comment: Option(String),
    condition: List(String),
    constraint: List(Element),
    content_reference: Option(String),
    default_value_address: Option(Address),
    default_value_age: Option(Age),
    default_value_annotation: Option(Annotation),
    default_value_attachment: Option(Attachment),
    default_value_base64binary: Option(String),
    default_value_boolean: Option(Bool),
    default_value_canonical: Option(String),
    default_value_code: Option(String),
    default_value_codeable_concept: Option(CodeableConcept),
    default_value_coding: Option(Coding),
    default_value_contact_detail: Option(ContactDetail),
    default_value_contact_point: Option(ContactPoint),
    default_value_contributor: Option(Contributor),
    default_value_count: Option(Count),
    default_value_data_requirement: Option(DataRequirement),
    default_value_date: Option(String),
    default_value_date_time: Option(String),
    default_value_decimal: Option(Float),
    default_value_distance: Option(Distance),
    default_value_dosage: Option(Dosage),
    default_value_duration: Option(Duration),
    default_value_expression: Option(Expression),
    default_value_human_name: Option(HumanName),
    default_value_id: Option(String),
    default_value_identifier: Option(Identifier),
    default_value_instant: Option(String),
    default_value_integer: Option(Int),
    default_value_markdown: Option(String),
    default_value_meta: Option(Meta),
    default_value_money: Option(Money),
    default_value_oid: Option(String),
    default_value_parameter_definition: Option(ParameterDefinition),
    default_value_period: Option(Period),
    default_value_positive_int: Option(Int),
    default_value_quantity: Option(Quantity),
    default_value_range: Option(Range),
    default_value_ratio: Option(Ratio),
    default_value_reference: Option(Reference),
    default_value_related_artifact: Option(RelatedArtifact),
    default_value_sampled_data: Option(SampledData),
    default_value_signature: Option(Signature),
    default_value_string: Option(String),
    default_value_time: Option(String),
    default_value_timing: Option(Timing),
    default_value_trigger_definition: Option(TriggerDefinition),
    default_value_unsigned_int: Option(Int),
    default_value_uri: Option(String),
    default_value_url: Option(String),
    default_value_usage_context: Option(UsageContext),
    default_value_uuid: Option(String),
    definition: Option(String),
    example: List(Element),
    extension: List(Extension),
    fixed_address: Option(Address),
    fixed_age: Option(Age),
    fixed_annotation: Option(Annotation),
    fixed_attachment: Option(Attachment),
    fixed_base64binary: Option(String),
    fixed_boolean: Option(Bool),
    fixed_canonical: Option(String),
    fixed_code: Option(String),
    fixed_codeable_concept: Option(CodeableConcept),
    fixed_coding: Option(Coding),
    fixed_contact_detail: Option(ContactDetail),
    fixed_contact_point: Option(ContactPoint),
    fixed_contributor: Option(Contributor),
    fixed_count: Option(Count),
    fixed_data_requirement: Option(DataRequirement),
    fixed_date: Option(String),
    fixed_date_time: Option(String),
    fixed_decimal: Option(Float),
    fixed_distance: Option(Distance),
    fixed_dosage: Option(Dosage),
    fixed_duration: Option(Duration),
    fixed_expression: Option(Expression),
    fixed_human_name: Option(HumanName),
    fixed_id: Option(String),
    fixed_identifier: Option(Identifier),
    fixed_instant: Option(String),
    fixed_integer: Option(Int),
    fixed_markdown: Option(String),
    fixed_meta: Option(Meta),
    fixed_money: Option(Money),
    fixed_oid: Option(String),
    fixed_parameter_definition: Option(ParameterDefinition),
    fixed_period: Option(Period),
    fixed_positive_int: Option(Int),
    fixed_quantity: Option(Quantity),
    fixed_range: Option(Range),
    fixed_ratio: Option(Ratio),
    fixed_reference: Option(Reference),
    fixed_related_artifact: Option(RelatedArtifact),
    fixed_sampled_data: Option(SampledData),
    fixed_signature: Option(Signature),
    fixed_string: Option(String),
    fixed_time: Option(String),
    fixed_timing: Option(Timing),
    fixed_trigger_definition: Option(TriggerDefinition),
    fixed_unsigned_int: Option(Int),
    fixed_uri: Option(String),
    fixed_url: Option(String),
    fixed_usage_context: Option(UsageContext),
    fixed_uuid: Option(String),
    id: Option(Dynamic),
    is_modifier: Option(Bool),
    is_modifier_reason: Option(String),
    is_summary: Option(Bool),
    label: Option(String),
    mapping: List(Element),
    max: Option(String),
    max_length: Option(Int),
    max_value_date: Option(String),
    max_value_date_time: Option(String),
    max_value_decimal: Option(Float),
    max_value_instant: Option(String),
    max_value_integer: Option(Int),
    max_value_positive_int: Option(Int),
    max_value_quantity: Option(Quantity),
    max_value_time: Option(String),
    max_value_unsigned_int: Option(Int),
    meaning_when_missing: Option(String),
    min: Option(Int),
    min_value_date: Option(String),
    min_value_date_time: Option(String),
    min_value_decimal: Option(Float),
    min_value_instant: Option(String),
    min_value_integer: Option(Int),
    min_value_positive_int: Option(Int),
    min_value_quantity: Option(Quantity),
    min_value_time: Option(String),
    min_value_unsigned_int: Option(Int),
    modifier_extension: List(Extension),
    must_support: Option(Bool),
    order_meaning: Option(String),
    path: Option(String),
    pattern_address: Option(Address),
    pattern_age: Option(Age),
    pattern_annotation: Option(Annotation),
    pattern_attachment: Option(Attachment),
    pattern_base64binary: Option(String),
    pattern_boolean: Option(Bool),
    pattern_canonical: Option(String),
    pattern_code: Option(String),
    pattern_codeable_concept: Option(CodeableConcept),
    pattern_coding: Option(Coding),
    pattern_contact_detail: Option(ContactDetail),
    pattern_contact_point: Option(ContactPoint),
    pattern_contributor: Option(Contributor),
    pattern_count: Option(Count),
    pattern_data_requirement: Option(DataRequirement),
    pattern_date: Option(String),
    pattern_date_time: Option(String),
    pattern_decimal: Option(Float),
    pattern_distance: Option(Distance),
    pattern_dosage: Option(Dosage),
    pattern_duration: Option(Duration),
    pattern_expression: Option(Expression),
    pattern_human_name: Option(HumanName),
    pattern_id: Option(String),
    pattern_identifier: Option(Identifier),
    pattern_instant: Option(String),
    pattern_integer: Option(Int),
    pattern_markdown: Option(String),
    pattern_meta: Option(Meta),
    pattern_money: Option(Money),
    pattern_oid: Option(String),
    pattern_parameter_definition: Option(ParameterDefinition),
    pattern_period: Option(Period),
    pattern_positive_int: Option(Int),
    pattern_quantity: Option(Quantity),
    pattern_range: Option(Range),
    pattern_ratio: Option(Ratio),
    pattern_reference: Option(Reference),
    pattern_related_artifact: Option(RelatedArtifact),
    pattern_sampled_data: Option(SampledData),
    pattern_signature: Option(Signature),
    pattern_string: Option(String),
    pattern_time: Option(String),
    pattern_timing: Option(Timing),
    pattern_trigger_definition: Option(TriggerDefinition),
    pattern_unsigned_int: Option(Int),
    pattern_uri: Option(String),
    pattern_url: Option(String),
    pattern_usage_context: Option(UsageContext),
    pattern_uuid: Option(String),
    representation: List(String),
    requirements: Option(String),
    short: Option(String),
    slice_is_constraining: Option(Bool),
    slice_name: Option(String),
    slicing: Option(Element),
    type_: List(Element),
  )
}

/// An interaction between a patient and healthcare provider(s) for the purpose of providing healthcare service(s) or assessing the health status of a patient.
pub type Encounter {
  Encounter(
    account: List(Reference),
    appointment: List(Reference),
    based_on: List(Reference),
    class: Option(Coding),
    class_history: List(BackboneElement),
    contained: List(Resource),
    diagnosis: List(BackboneElement),
    episode_of_care: List(Reference),
    extension: List(Extension),
    hospitalization: Option(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    length: Option(Duration),
    location: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    part_of: Option(Reference),
    participant: List(BackboneElement),
    period: Option(Period),
    priority: Option(CodeableConcept),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    service_provider: Option(Reference),
    service_type: Option(CodeableConcept),
    status: Option(String),
    status_history: List(BackboneElement),
    subject: Option(Reference),
    text: Option(Narrative),
    type_: List(CodeableConcept),
  )
}

/// The technical details of an endpoint that can be used for electronic services, such as for web services providing XDS.b or a REST endpoint for another FHIR server. This may include any security context information.
pub type Endpoint {
  Endpoint(
    address: Option(String),
    connection_type: Option(Coding),
    contact: List(ContactPoint),
    contained: List(Resource),
    extension: List(Extension),
    header: List(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    managing_organization: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    payload_mime_type: List(String),
    payload_type: List(CodeableConcept),
    period: Option(Period),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// This resource provides the insurance enrollment details to the insurer regarding a specified coverage.
pub type EnrollmentRequest {
  EnrollmentRequest(
    candidate: Option(Reference),
    contained: List(Resource),
    coverage: Option(Reference),
    created: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    insurer: Option(Reference),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    provider: Option(Reference),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// This resource provides enrollment and plan details from the processing of an EnrollmentRequest resource.
pub type EnrollmentResponse {
  EnrollmentResponse(
    contained: List(Resource),
    created: Option(String),
    disposition: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    organization: Option(Reference),
    outcome: Option(String),
    request: Option(Reference),
    request_provider: Option(Reference),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// An association between a patient and an organization / healthcare provider(s) during which time encounters may occur. The managing organization assumes a level of responsibility for the patient during this time.
pub type EpisodeOfCare {
  EpisodeOfCare(
    account: List(Reference),
    care_manager: Option(Reference),
    contained: List(Resource),
    diagnosis: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    managing_organization: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    patient: Option(Reference),
    period: Option(Period),
    referral_request: List(Reference),
    status: Option(String),
    status_history: List(BackboneElement),
    team: List(Reference),
    text: Option(Narrative),
    type_: List(CodeableConcept),
  )
}

/// Logical Model: A pattern to be followed by resources that represent the performance of some activity, possibly in accordance with a request or service definition.
pub type Event {
  Event(
    based_on: List(Reference),
    code: Option(CodeableConcept),
    encounter: Option(Reference),
    identifier: List(Identifier),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    location: Option(Reference),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    occurrence_timing: Option(Timing),
    part_of: List(Reference),
    performer: List(Element),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    recorded: Option(String),
    reported_boolean: Option(Bool),
    reported_reference: Option(Reference),
    research_study: List(Reference),
    status: Option(String),
    status_reason: Option(CodeableConcept),
    subject: Option(Reference),
  )
}

/// The EventDefinition resource provides a reusable description of when a particular event can occur.
pub type EventDefinition {
  EventDefinition(
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    trigger: List(TriggerDefinition),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// The Evidence resource describes the conditional state (population and any exposures being compared within the population) and outcome (if specified) that the knowledge (evidence, assertion, recommendation) is about.
pub type Evidence {
  Evidence(
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    exposure_background: Option(Reference),
    exposure_variant: List(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    note: List(Annotation),
    outcome: List(Reference),
    publisher: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    short_title: Option(String),
    status: Option(String),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// The EvidenceVariable resource describes a "PICO" element that knowledge (evidence, assertion, recommendation) is about.
pub type EvidenceVariable {
  EvidenceVariable(
    approval_date: Option(String),
    author: List(ContactDetail),
    characteristic: List(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    note: List(Annotation),
    publisher: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    short_title: Option(String),
    status: Option(String),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Example of workflow instance.
pub type ExampleScenario {
  ExampleScenario(
    actor: List(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instance: List(BackboneElement),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    process: List(BackboneElement),
    publisher: Option(String),
    purpose: Option(String),
    status: Option(String),
    text: Option(Narrative),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
    workflow: List(String),
  )
}

/// This resource provides: the claim details; adjudication details from the processing of a Claim; and optionally account balance information, for informing the subscriber of the benefits provided.
pub type ExplanationOfBenefit {
  ExplanationOfBenefit(
    accident: Option(BackboneElement),
    add_item: List(BackboneElement),
    adjudication: List(Dynamic),
    benefit_balance: List(BackboneElement),
    benefit_period: Option(Period),
    billable_period: Option(Period),
    care_team: List(BackboneElement),
    claim: Option(Reference),
    claim_response: Option(Reference),
    contained: List(Resource),
    created: Option(String),
    diagnosis: List(BackboneElement),
    disposition: Option(String),
    enterer: Option(Reference),
    extension: List(Extension),
    facility: Option(Reference),
    form: Option(Attachment),
    form_code: Option(CodeableConcept),
    funds_reserve: Option(CodeableConcept),
    funds_reserve_requested: Option(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    insurance: List(BackboneElement),
    insurer: Option(Reference),
    item: List(BackboneElement),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    original_prescription: Option(Reference),
    outcome: Option(String),
    patient: Option(Reference),
    payee: Option(BackboneElement),
    payment: Option(BackboneElement),
    pre_auth_ref: List(String),
    pre_auth_ref_period: List(Period),
    precedence: Option(Int),
    prescription: Option(Reference),
    priority: Option(CodeableConcept),
    procedure: List(BackboneElement),
    process_note: List(BackboneElement),
    provider: Option(Reference),
    referral: Option(Reference),
    related: List(BackboneElement),
    status: Option(String),
    sub_type: Option(CodeableConcept),
    supporting_info: List(BackboneElement),
    text: Option(Narrative),
    total: List(BackboneElement),
    type_: Option(CodeableConcept),
    use_: Option(String),
  )
}

/// Base StructureDefinition for Expression Type: A expression that is evaluated in a specified context and returns a value. The context of use of the expression must specify the context in which the expression is evaluated, and how the result of the expression is used.
pub type Expression {
  Expression(
    description: Option(String),
    expression: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    language: Option(String),
    name: Option(String),
    reference: Option(String),
  )
}

/// Base StructureDefinition for Extension Type: Optional Extension Element - found in all resources.
pub type Extension {
  Extension(
    extension: List(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Logical Model: Who What When Where Why - Common pattern for all resources that deals with attribution.
pub type FiveWs {
  FiveWs(
    actor: List(Reference),
    author: List(Reference),
    cause: List(Reference),
    class: List(CodeableConcept),
    context: Option(Reference),
    done_date_time: Option(String),
    done_period: Option(Period),
    grade: Option(CodeableConcept),
    identifier: List(Identifier),
    init: Option(String),
    planned: List(Timing),
    recorded: Option(String),
    source: List(Reference),
    status: Option(String),
    subject: List(Reference),
    version: Option(String),
    what_codeable_concept: Option(CodeableConcept),
    what_reference: Option(Reference),
    where_codeable_concept: List(CodeableConcept),
    where_reference: List(Reference),
    who: List(Reference),
    why_codeable_concept: List(CodeableConcept),
    why_reference: List(Reference),
    witness: List(Reference),
  )
}

/// Prospective warnings of potential issues when providing care to the patient.
pub type Flag {
  Flag(
    author: Option(Reference),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    contained: List(Resource),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    period: Option(Period),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// Describes the intended objective(s) for a patient, group or organization care, for example, weight loss, restoring an activity of daily living, obtaining herd immunity via immunization, meeting a process improvement objective, etc.
pub type Goal {
  Goal(
    achievement_status: Option(CodeableConcept),
    addresses: List(Reference),
    category: List(CodeableConcept),
    contained: List(Resource),
    description: Option(CodeableConcept),
    expressed_by: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    lifecycle_status: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    outcome_code: List(CodeableConcept),
    outcome_reference: List(Reference),
    priority: Option(CodeableConcept),
    start_codeable_concept: Option(CodeableConcept),
    start_date: Option(String),
    status_date: Option(String),
    status_reason: Option(String),
    subject: Option(Reference),
    target: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// A formal computable definition of a graph of resources - that is, a coherent set of resources that form a graph by following references. The Graph Definition resource defines a set and makes rules about the set.
pub type GraphDefinition {
  GraphDefinition(
    contact: List(ContactDetail),
    contained: List(Resource),
    date: Option(String),
    description: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    link: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    profile: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    start: Option(String),
    status: Option(String),
    text: Option(Narrative),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Represents a defined collection of entities that may be discussed or acted upon collectively but which are not expected to act collectively, and are not formally or legally recognized; i.e. a collection of entities that isn't an Organization.
pub type Group {
  Group(
    active: Option(Bool),
    actual: Option(Bool),
    characteristic: List(BackboneElement),
    code: Option(CodeableConcept),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    managing_entity: Option(Reference),
    member: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    quantity: Option(Int),
    text: Option(Narrative),
    type_: Option(String),
  )
}

/// A guidance response is the formal response to a guidance request, including any output parameters returned by the evaluation, as well as the description of any proposed actions to be taken.
pub type GuidanceResponse {
  GuidanceResponse(
    contained: List(Resource),
    data_requirement: List(DataRequirement),
    encounter: Option(Reference),
    evaluation_message: List(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    module_canonical: Option(String),
    module_codeable_concept: Option(CodeableConcept),
    module_uri: Option(String),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    output_parameters: Option(Reference),
    performer: Option(Reference),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    request_identifier: Option(Identifier),
    result: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// The details of a healthcare service available at a location.
pub type HealthcareService {
  HealthcareService(
    active: Option(Bool),
    appointment_required: Option(Bool),
    availability_exceptions: Option(String),
    available_time: List(BackboneElement),
    category: List(CodeableConcept),
    characteristic: List(CodeableConcept),
    comment: Option(String),
    communication: List(CodeableConcept),
    contained: List(Resource),
    coverage_area: List(Reference),
    eligibility: List(BackboneElement),
    endpoint: List(Reference),
    extension: List(Extension),
    extra_details: Option(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    location: List(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    not_available: List(BackboneElement),
    photo: Option(Attachment),
    program: List(CodeableConcept),
    provided_by: Option(Reference),
    referral_method: List(CodeableConcept),
    service_provision_code: List(CodeableConcept),
    specialty: List(CodeableConcept),
    telecom: List(ContactPoint),
    text: Option(Narrative),
    type_: List(CodeableConcept),
  )
}

/// Base StructureDefinition for HumanName Type: A human's name with the ability to identify parts and usage.
pub type HumanName {
  HumanName(
    extension: List(Extension),
    family: Option(String),
    given: List(String),
    id: Option(Dynamic),
    period: Option(Period),
    prefix: List(String),
    suffix: List(String),
    text: Option(String),
    use_: Option(String),
  )
}

/// Base StructureDefinition for Identifier Type: An identifier - identifies some entity uniquely and unambiguously. Typically this is used for business identifiers.
pub type Identifier {
  Identifier(
    assigner: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    period: Option(Period),
    system: Option(String),
    type_: Option(CodeableConcept),
    use_: Option(String),
    value: Option(String),
  )
}

/// Representation of the content produced in a DICOM imaging study. A study comprises a set of series, each of which includes a set of Service-Object Pair Instances (SOP Instances - images or other data) acquired or produced in a common context.  A series is of only one modality (e.g. X-ray, CT, MR, ultrasound), but a study may have multiple series of different modalities.
pub type ImagingStudy {
  ImagingStudy(
    based_on: List(Reference),
    contained: List(Resource),
    description: Option(String),
    encounter: Option(Reference),
    endpoint: List(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpreter: List(Reference),
    language: Option(String),
    location: Option(Reference),
    meta: Option(Meta),
    modality: List(Coding),
    modifier_extension: List(Extension),
    note: List(Annotation),
    number_of_instances: Option(Int),
    number_of_series: Option(Int),
    procedure_code: List(CodeableConcept),
    procedure_reference: Option(Reference),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    referrer: Option(Reference),
    series: List(BackboneElement),
    started: Option(String),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// Describes the event of a patient being administered a vaccine or a record of an immunization as reported by a patient, a clinician or another party.
pub type Immunization {
  Immunization(
    contained: List(Resource),
    dose_quantity: Option(Quantity),
    education: List(BackboneElement),
    encounter: Option(Reference),
    expiration_date: Option(String),
    extension: List(Extension),
    funding_source: Option(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    is_subpotent: Option(Bool),
    language: Option(String),
    location: Option(Reference),
    lot_number: Option(String),
    manufacturer: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    occurrence_string: Option(String),
    patient: Option(Reference),
    performer: List(BackboneElement),
    primary_source: Option(Bool),
    program_eligibility: List(CodeableConcept),
    protocol_applied: List(BackboneElement),
    reaction: List(BackboneElement),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    recorded: Option(String),
    report_origin: Option(CodeableConcept),
    route: Option(CodeableConcept),
    site: Option(CodeableConcept),
    status: Option(String),
    status_reason: Option(CodeableConcept),
    subpotent_reason: List(CodeableConcept),
    text: Option(Narrative),
    vaccine_code: Option(CodeableConcept),
  )
}

/// Describes a comparison of an immunization event against published recommendations to determine if the administration is "valid" in relation to those  recommendations.
pub type ImmunizationEvaluation {
  ImmunizationEvaluation(
    authority: Option(Reference),
    contained: List(Resource),
    date: Option(String),
    description: Option(String),
    dose_number_positive_int: Option(Int),
    dose_number_string: Option(String),
    dose_status: Option(CodeableConcept),
    dose_status_reason: List(CodeableConcept),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    immunization_event: Option(Reference),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    patient: Option(Reference),
    series: Option(String),
    series_doses_positive_int: Option(Int),
    series_doses_string: Option(String),
    status: Option(String),
    target_disease: Option(CodeableConcept),
    text: Option(Narrative),
  )
}

/// A patient's point-in-time set of recommendations (i.e. forecasting) according to a published schedule with optional supporting justification.
pub type ImmunizationRecommendation {
  ImmunizationRecommendation(
    authority: Option(Reference),
    contained: List(Resource),
    date: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    patient: Option(Reference),
    recommendation: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// A set of rules of how a particular interoperability or standards problem is solved - typically through the use of FHIR resources. This resource is used to gather all the parts of an implementation guide into a logical whole and to publish a computable definition of all the parts.
pub type ImplementationGuide {
  ImplementationGuide(
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    definition: Option(BackboneElement),
    depends_on: List(BackboneElement),
    description: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    fhir_version: List(String),
    global: List(BackboneElement),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    license: Option(String),
    manifest: Option(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    package_id: Option(String),
    publisher: Option(String),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Details of a Health Insurance product/plan provided by an organization.
pub type InsurancePlan {
  InsurancePlan(
    administered_by: Option(Reference),
    alias: List(String),
    contact: List(BackboneElement),
    contained: List(Resource),
    coverage: List(BackboneElement),
    coverage_area: List(Reference),
    endpoint: List(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    network: List(Reference),
    owned_by: Option(Reference),
    period: Option(Period),
    plan: List(BackboneElement),
    status: Option(String),
    text: Option(Narrative),
    type_: List(CodeableConcept),
  )
}

/// Invoice containing collected ChargeItems from an Account with calculated individual and total price for Billing purpose.
pub type Invoice {
  Invoice(
    account: Option(Reference),
    cancelled_reason: Option(String),
    contained: List(Resource),
    date: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    issuer: Option(Reference),
    language: Option(String),
    line_item: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    participant: List(BackboneElement),
    payment_terms: Option(String),
    recipient: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    total_gross: Option(Money),
    total_net: Option(Money),
    total_price_component: List(Dynamic),
    type_: Option(CodeableConcept),
  )
}

/// The Library resource is a general-purpose container for knowledge asset definitions. It can be used to describe and expose existing knowledge assets such as logic libraries and information model descriptions, as well as to describe a collection of knowledge assets.
pub type Library {
  Library(
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    content: List(Attachment),
    copyright: Option(String),
    data_requirement: List(DataRequirement),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    parameter: List(ParameterDefinition),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Identifies two or more records (resource instances) that refer to the same real-world "occurrence".
pub type Linkage {
  Linkage(
    active: Option(Bool),
    author: Option(Reference),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    item: List(BackboneElement),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    text: Option(Narrative),
  )
}

/// A list is a curated collection of resources.
pub type ListType {
  ListType(
    code: Option(CodeableConcept),
    contained: List(Resource),
    date: Option(String),
    empty_reason: Option(CodeableConcept),
    encounter: Option(Reference),
    entry: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    mode: Option(String),
    modifier_extension: List(Extension),
    note: List(Annotation),
    ordered_by: Option(CodeableConcept),
    source: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    title: Option(String),
  )
}

/// Details and position information for a physical place where services are provided and resources and participants may be stored, found, contained, or accommodated.
pub type Location {
  Location(
    address: Option(Address),
    alias: List(String),
    availability_exceptions: Option(String),
    contained: List(Resource),
    description: Option(String),
    endpoint: List(Reference),
    extension: List(Extension),
    hours_of_operation: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    managing_organization: Option(Reference),
    meta: Option(Meta),
    mode: Option(String),
    modifier_extension: List(Extension),
    name: Option(String),
    operational_status: Option(Coding),
    part_of: Option(Reference),
    physical_type: Option(CodeableConcept),
    position: Option(BackboneElement),
    status: Option(String),
    telecom: List(ContactPoint),
    text: Option(Narrative),
    type_: List(CodeableConcept),
  )
}

/// Base StructureDefinition for MarketingStatus Type: The marketing status describes the date when a medicinal product is actually put on the market or the date as of which it is no longer available.
pub type MarketingStatus {
  MarketingStatus(
    country: Option(CodeableConcept),
    date_range: Option(Period),
    extension: List(Extension),
    id: Option(Dynamic),
    jurisdiction: Option(CodeableConcept),
    modifier_extension: List(Extension),
    restore_date: Option(String),
    status: Option(CodeableConcept),
  )
}

/// The Measure resource provides the definition of a quality measure.
pub type Measure {
  Measure(
    approval_date: Option(String),
    author: List(ContactDetail),
    clinical_recommendation_statement: Option(String),
    composite_scoring: Option(CodeableConcept),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    definition: List(String),
    description: Option(String),
    disclaimer: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    group: List(BackboneElement),
    guidance: Option(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    improvement_notation: Option(CodeableConcept),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    library: List(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    rate_aggregation: Option(String),
    rationale: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    risk_adjustment: Option(String),
    scoring: Option(CodeableConcept),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    supplemental_data: List(BackboneElement),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: List(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// The MeasureReport resource contains the results of the calculation of a measure; and optionally a reference to the resources involved in that calculation.
pub type MeasureReport {
  MeasureReport(
    contained: List(Resource),
    date: Option(String),
    evaluated_resource: List(Reference),
    extension: List(Extension),
    group: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    improvement_notation: Option(CodeableConcept),
    language: Option(String),
    measure: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    period: Option(Period),
    reporter: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    type_: Option(String),
  )
}

/// A photo, video, or audio recording acquired or used in healthcare. The actual content may be inline or provided by direct reference.
pub type Media {
  Media(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    contained: List(Resource),
    content: Option(Attachment),
    created_date_time: Option(String),
    created_period: Option(Period),
    device: Option(Reference),
    device_name: Option(String),
    duration: Option(Float),
    encounter: Option(Reference),
    extension: List(Extension),
    frames: Option(Int),
    height: Option(Int),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modality: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    operator: Option(Reference),
    part_of: List(Reference),
    reason_code: List(CodeableConcept),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
    view: Option(CodeableConcept),
    width: Option(Int),
  )
}

/// This resource is primarily used for the identification and definition of a medication for the purposes of prescribing, dispensing, and administering a medication as well as for making statements about medication use.
pub type Medication {
  Medication(
    amount: Option(Ratio),
    batch: Option(BackboneElement),
    code: Option(CodeableConcept),
    contained: List(Resource),
    extension: List(Extension),
    form: Option(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    ingredient: List(BackboneElement),
    language: Option(String),
    manufacturer: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// Describes the event of a patient consuming or otherwise being administered a medication.  This may be as simple as swallowing a tablet or it may be a long running infusion.  Related resources tie this event to the authorizing prescription, and the specific encounter between patient and health care practitioner.
pub type MedicationAdministration {
  MedicationAdministration(
    category: Option(CodeableConcept),
    contained: List(Resource),
    context: Option(Reference),
    device: List(Reference),
    dosage: Option(BackboneElement),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    event_history: List(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates: List(String),
    language: Option(String),
    medication_codeable_concept: Option(CodeableConcept),
    medication_reference: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(BackboneElement),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    request: Option(Reference),
    status: Option(String),
    status_reason: List(CodeableConcept),
    subject: Option(Reference),
    supporting_information: List(Reference),
    text: Option(Narrative),
  )
}

/// Indicates that a medication product is to be or has been dispensed for a named person/patient.  This includes a description of the medication product (supply) provided and the instructions for administering the medication.  The medication dispense is the result of a pharmacy system responding to a medication order.
pub type MedicationDispense {
  MedicationDispense(
    authorizing_prescription: List(Reference),
    category: Option(CodeableConcept),
    contained: List(Resource),
    context: Option(Reference),
    days_supply: Option(Quantity),
    destination: Option(Reference),
    detected_issue: List(Reference),
    dosage_instruction: List(Dosage),
    event_history: List(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    location: Option(Reference),
    medication_codeable_concept: Option(CodeableConcept),
    medication_reference: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(BackboneElement),
    quantity: Option(Quantity),
    receiver: List(Reference),
    status: Option(String),
    status_reason_codeable_concept: Option(CodeableConcept),
    status_reason_reference: Option(Reference),
    subject: Option(Reference),
    substitution: Option(BackboneElement),
    supporting_information: List(Reference),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
    when_handed_over: Option(String),
    when_prepared: Option(String),
  )
}

/// Information about a medication that is used to support knowledge.
pub type MedicationKnowledge {
  MedicationKnowledge(
    administration_guidelines: List(BackboneElement),
    amount: Option(Quantity),
    associated_medication: List(Reference),
    code: Option(CodeableConcept),
    contained: List(Resource),
    contraindication: List(Reference),
    cost: List(BackboneElement),
    dose_form: Option(CodeableConcept),
    drug_characteristic: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    ingredient: List(BackboneElement),
    intended_route: List(CodeableConcept),
    kinetics: List(BackboneElement),
    language: Option(String),
    manufacturer: Option(Reference),
    medicine_classification: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    monitoring_program: List(BackboneElement),
    monograph: List(BackboneElement),
    packaging: Option(BackboneElement),
    preparation_instruction: Option(String),
    product_type: List(CodeableConcept),
    regulatory: List(BackboneElement),
    related_medication_knowledge: List(BackboneElement),
    status: Option(String),
    synonym: List(String),
    text: Option(Narrative),
  )
}

/// An order or request for both supply of the medication and the instructions for administration of the medication to a patient. The resource is called "MedicationRequest" rather than "MedicationPrescription" or "MedicationOrder" to generalize the use across inpatient and outpatient settings, including care plans, etc., and to harmonize with workflow patterns.
pub type MedicationRequest {
  MedicationRequest(
    authored_on: Option(String),
    based_on: List(Reference),
    category: List(CodeableConcept),
    contained: List(Resource),
    course_of_therapy_type: Option(CodeableConcept),
    detected_issue: List(Reference),
    dispense_request: Option(BackboneElement),
    do_not_perform: Option(Bool),
    dosage_instruction: List(Dosage),
    encounter: Option(Reference),
    event_history: List(Reference),
    extension: List(Extension),
    group_identifier: Option(Identifier),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    insurance: List(Reference),
    intent: Option(String),
    language: Option(String),
    medication_codeable_concept: Option(CodeableConcept),
    medication_reference: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    performer: Option(Reference),
    performer_type: Option(CodeableConcept),
    prior_prescription: Option(Reference),
    priority: Option(String),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    recorder: Option(Reference),
    reported_boolean: Option(Bool),
    reported_reference: Option(Reference),
    requester: Option(Reference),
    status: Option(String),
    status_reason: Option(CodeableConcept),
    subject: Option(Reference),
    substitution: Option(BackboneElement),
    supporting_information: List(Reference),
    text: Option(Narrative),
  )
}

/// A record of a medication that is being consumed by a patient.   A MedicationStatement may indicate that the patient may be taking the medication now or has taken the medication in the past or will be taking the medication in the future.  The source of this information can be the patient, significant other (such as a family member or spouse), or a clinician.  A common scenario where this information is captured is during the history taking process during a patient visit or stay.   The medication information may come from sources such as the patient's memory, from a prescription bottle,  or from a list of medications the patient, clinician or other party maintains. 
/// 
/// The primary difference between a medication statement and a medication administration is that the medication administration has complete administration information and is based on actual administration information from the person who administered the medication.  A medication statement is often, if not always, less specific.  There is no required date/time when the medication was administered, in fact we only know that a source has reported the patient is taking this medication, where details such as time, quantity, or rate or even medication product may be incomplete or missing or less precise.  As stated earlier, the medication statement information may come from the patient's memory, from a prescription bottle or from a list of medications the patient, clinician or other party maintains.  Medication administration is more formal and is not missing detailed information.
pub type MedicationStatement {
  MedicationStatement(
    based_on: List(Reference),
    category: Option(CodeableConcept),
    contained: List(Resource),
    context: Option(Reference),
    date_asserted: Option(String),
    derived_from: List(Reference),
    dosage: List(Dosage),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    information_source: Option(Reference),
    language: Option(String),
    medication_codeable_concept: Option(CodeableConcept),
    medication_reference: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    status: Option(String),
    status_reason: List(CodeableConcept),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// Detailed definition of a medicinal product, typically for uses other than direct patient care (e.g. regulatory use).
pub type MedicinalProduct {
  MedicinalProduct(
    additional_monitoring_indicator: Option(CodeableConcept),
    attached_document: List(Reference),
    clinical_trial: List(Reference),
    combined_pharmaceutical_dose_form: Option(CodeableConcept),
    contact: List(Reference),
    contained: List(Resource),
    cross_reference: List(Identifier),
    domain: Option(Coding),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    legal_status_of_supply: Option(CodeableConcept),
    manufacturing_business_operation: List(BackboneElement),
    marketing_status: List(MarketingStatus),
    master_file: List(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: List(BackboneElement),
    packaged_medicinal_product: List(Reference),
    paediatric_use_indicator: Option(CodeableConcept),
    pharmaceutical_product: List(Reference),
    product_classification: List(CodeableConcept),
    special_designation: List(BackboneElement),
    special_measures: List(String),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
  )
}

/// The regulatory authorization of a medicinal product.
pub type MedicinalProductAuthorization {
  MedicinalProductAuthorization(
    contained: List(Resource),
    country: List(CodeableConcept),
    data_exclusivity_period: Option(Period),
    date_of_first_authorization: Option(String),
    extension: List(Extension),
    holder: Option(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    international_birth_date: Option(String),
    jurisdiction: List(CodeableConcept),
    jurisdictional_authorization: List(BackboneElement),
    language: Option(String),
    legal_basis: Option(CodeableConcept),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    procedure: Option(BackboneElement),
    regulator: Option(Reference),
    restore_date: Option(String),
    status: Option(CodeableConcept),
    status_date: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    validity_period: Option(Period),
  )
}

/// The clinical particulars - indications, contraindications etc. of a medicinal product, including for regulatory purposes.
pub type MedicinalProductContraindication {
  MedicinalProductContraindication(
    comorbidity: List(CodeableConcept),
    contained: List(Resource),
    disease: Option(CodeableConcept),
    disease_status: Option(CodeableConcept),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    other_therapy: List(BackboneElement),
    population: List(Population),
    subject: List(Reference),
    text: Option(Narrative),
    therapeutic_indication: List(Reference),
  )
}

/// Indication for the Medicinal Product.
pub type MedicinalProductIndication {
  MedicinalProductIndication(
    comorbidity: List(CodeableConcept),
    contained: List(Resource),
    disease_status: Option(CodeableConcept),
    disease_symptom_procedure: Option(CodeableConcept),
    duration: Option(Quantity),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    intended_effect: Option(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    other_therapy: List(BackboneElement),
    population: List(Population),
    subject: List(Reference),
    text: Option(Narrative),
    undesirable_effect: List(Reference),
  )
}

/// An ingredient of a manufactured item or pharmaceutical product.
pub type MedicinalProductIngredient {
  MedicinalProductIngredient(
    allergenic_indicator: Option(Bool),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    manufacturer: List(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    role: Option(CodeableConcept),
    specified_substance: List(BackboneElement),
    substance: Option(BackboneElement),
    text: Option(Narrative),
  )
}

/// The interactions of the medicinal product with other medicinal products, or other forms of interactions.
pub type MedicinalProductInteraction {
  MedicinalProductInteraction(
    contained: List(Resource),
    description: Option(String),
    effect: Option(CodeableConcept),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    incidence: Option(CodeableConcept),
    interactant: List(BackboneElement),
    language: Option(String),
    management: Option(CodeableConcept),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    subject: List(Reference),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
  )
}

/// The manufactured item as contained in the packaged medicinal product.
pub type MedicinalProductManufactured {
  MedicinalProductManufactured(
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    ingredient: List(Reference),
    language: Option(String),
    manufactured_dose_form: Option(CodeableConcept),
    manufacturer: List(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    other_characteristics: List(CodeableConcept),
    physical_characteristics: Option(ProdCharacteristic),
    quantity: Option(Quantity),
    text: Option(Narrative),
    unit_of_presentation: Option(CodeableConcept),
  )
}

/// A medicinal product in a container or package.
pub type MedicinalProductPackaged {
  MedicinalProductPackaged(
    batch_identifier: List(BackboneElement),
    contained: List(Resource),
    description: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    legal_status_of_supply: Option(CodeableConcept),
    manufacturer: List(Reference),
    marketing_authorization: Option(Reference),
    marketing_status: List(MarketingStatus),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    package_item: List(BackboneElement),
    subject: List(Reference),
    text: Option(Narrative),
  )
}

/// A pharmaceutical product described in terms of its composition and dose form.
pub type MedicinalProductPharmaceutical {
  MedicinalProductPharmaceutical(
    administrable_dose_form: Option(CodeableConcept),
    characteristics: List(BackboneElement),
    contained: List(Resource),
    device: List(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    ingredient: List(Reference),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    route_of_administration: List(BackboneElement),
    text: Option(Narrative),
    unit_of_presentation: Option(CodeableConcept),
  )
}

/// Describe the undesirable effects of the medicinal product.
pub type MedicinalProductUndesirableEffect {
  MedicinalProductUndesirableEffect(
    classification: Option(CodeableConcept),
    contained: List(Resource),
    extension: List(Extension),
    frequency_of_occurrence: Option(CodeableConcept),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    population: List(Population),
    subject: List(Reference),
    symptom_condition_effect: Option(CodeableConcept),
    text: Option(Narrative),
  )
}

/// Defines the characteristics of a message that can be shared between systems, including the type of event that initiates the message, the content to be transmitted and what response(s), if any, are permitted.
pub type MessageDefinition {
  MessageDefinition(
    allowed_response: List(BackboneElement),
    base: Option(String),
    category: Option(String),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    event_coding: Option(Coding),
    event_uri: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    focus: List(BackboneElement),
    graph: List(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    parent: List(String),
    publisher: Option(String),
    purpose: Option(String),
    replaces: List(String),
    response_required: Option(String),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// The header for a message exchange that is either requesting or responding to an action.  The reference(s) that are the subject of the action as well as other information related to the action are typically transmitted in a bundle in which the MessageHeader resource instance is the first resource in the bundle.
pub type MessageHeader {
  MessageHeader(
    author: Option(Reference),
    contained: List(Resource),
    definition: Option(String),
    destination: List(BackboneElement),
    enterer: Option(Reference),
    event_coding: Option(Coding),
    event_uri: Option(String),
    extension: List(Extension),
    focus: List(Reference),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    reason: Option(CodeableConcept),
    response: Option(BackboneElement),
    responsible: Option(Reference),
    sender: Option(Reference),
    source: Option(BackboneElement),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for Meta Type: The metadata about a resource. This is content in the resource that is maintained by the infrastructure. Changes to the content might not always be associated with version changes to the resource.
pub type Meta {
  Meta(
    extension: List(Extension),
    id: Option(Dynamic),
    last_updated: Option(String),
    profile: List(String),
    security: List(Coding),
    source: Option(String),
    tag: List(Coding),
    version_id: Option(String),
  )
}

/// Common Ancestor declaration for conformance and knowledge artifact resources.
pub type MetadataResource {
  MetadataResource(
    contact: List(ContactDetail),
    contained: List(Resource),
    date: Option(String),
    description: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Raw data describing a biological sequence.
pub type MolecularSequence {
  MolecularSequence(
    contained: List(Resource),
    coordinate_system: Option(Int),
    device: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    observed_seq: Option(String),
    patient: Option(Reference),
    performer: Option(Reference),
    pointer: List(Reference),
    quality: List(BackboneElement),
    quantity: Option(Quantity),
    read_coverage: Option(Int),
    reference_seq: Option(BackboneElement),
    repository: List(BackboneElement),
    specimen: Option(Reference),
    structure_variant: List(BackboneElement),
    text: Option(Narrative),
    type_: Option(String),
    variant: List(BackboneElement),
  )
}

/// Base StructureDefinition for Money Type: An amount of economic utility in some recognized currency.
pub type Money {
  Money(
    currency: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    value: Option(Float),
  )
}

/// An amount of money. With regard to precision, see [Decimal Precision](datatypes.html#precision)
pub type MoneyQuantity {
  MoneyQuantity(
    code: Option(String),
    comparator: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    system: Option(String),
    unit: Option(String),
    value: Option(Float),
  )
}

/// A curated namespace that issues unique symbols within that namespace for the identification of concepts, people, devices, etc.  Represents a "System" used within the Identifier and Coding data types.
pub type NamingSystem {
  NamingSystem(
    contact: List(ContactDetail),
    contained: List(Resource),
    date: Option(String),
    description: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    kind: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    responsible: Option(String),
    status: Option(String),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
    unique_id: List(BackboneElement),
    usage: Option(String),
    use_context: List(UsageContext),
  )
}

/// Base StructureDefinition for Narrative Type: A human-readable summary of the resource conveying the essential clinical and business information for the resource.
pub type Narrative {
  Narrative(
    div: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    status: Option(String),
  )
}

/// A request to supply a diet, formula feeding (enteral) or oral nutritional supplement to a patient/resident.
pub type NutritionOrder {
  NutritionOrder(
    allergy_intolerance: List(Reference),
    contained: List(Resource),
    date_time: Option(String),
    encounter: Option(Reference),
    enteral_formula: Option(BackboneElement),
    exclude_food_modifier: List(CodeableConcept),
    extension: List(Extension),
    food_preference_modifier: List(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates: List(String),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    intent: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    oral_diet: Option(BackboneElement),
    orderer: Option(Reference),
    patient: Option(Reference),
    status: Option(String),
    supplement: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// Measurements and simple assertions made about a patient, device or other subject.
pub type Observation {
  Observation(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_instant: Option(String),
    effective_period: Option(Period),
    effective_timing: Option(Timing),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value_boolean: Option(Bool),
    value_codeable_concept: Option(CodeableConcept),
    value_date_time: Option(String),
    value_integer: Option(Int),
    value_period: Option(Period),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_sampled_data: Option(SampledData),
    value_string: Option(String),
    value_time: Option(String),
  )
}

/// Set of definitional characteristics for a kind of observation or measurement produced or consumed by an orderable health care service.
pub type ObservationDefinition {
  ObservationDefinition(
    abnormal_coded_value_set: Option(Reference),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    contained: List(Resource),
    critical_coded_value_set: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    multiple_results_allowed: Option(Bool),
    normal_coded_value_set: Option(Reference),
    permitted_data_type: List(String),
    preferred_report_name: Option(String),
    qualified_interval: List(BackboneElement),
    quantitative_details: Option(BackboneElement),
    text: Option(Narrative),
    valid_coded_value_set: Option(Reference),
  )
}

/// A formal computable definition of an operation (on the RESTful interface) or a named query (using the search interaction).
pub type OperationDefinition {
  OperationDefinition(
    affects_state: Option(Bool),
    base: Option(String),
    code: Option(String),
    comment: Option(String),
    contact: List(ContactDetail),
    contained: List(Resource),
    date: Option(String),
    description: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    input_profile: Option(String),
    instance: Option(Bool),
    jurisdiction: List(CodeableConcept),
    kind: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    output_profile: Option(String),
    overload: List(BackboneElement),
    parameter: List(BackboneElement),
    publisher: Option(String),
    purpose: Option(String),
    resource: List(String),
    status: Option(String),
    system: Option(Bool),
    text: Option(Narrative),
    title: Option(String),
    type_: Option(Bool),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// A collection of error, warning, or information messages that result from a system action.
pub type OperationOutcome {
  OperationOutcome(
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    issue: List(BackboneElement),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    text: Option(Narrative),
  )
}

/// A formally or informally recognized grouping of people or organizations formed for the purpose of achieving some form of collective action.  Includes companies, institutions, corporations, departments, community groups, healthcare practice groups, payer/insurer, etc.
pub type Organization {
  Organization(
    active: Option(Bool),
    address: List(Address),
    alias: List(String),
    contact: List(BackboneElement),
    contained: List(Resource),
    endpoint: List(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    part_of: Option(Reference),
    telecom: List(ContactPoint),
    text: Option(Narrative),
    type_: List(CodeableConcept),
  )
}

/// Defines an affiliation/assotiation/relationship between 2 distinct oganizations, that is not a part-of relationship/sub-division relationship.
pub type OrganizationAffiliation {
  OrganizationAffiliation(
    active: Option(Bool),
    code: List(CodeableConcept),
    contained: List(Resource),
    endpoint: List(Reference),
    extension: List(Extension),
    healthcare_service: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    location: List(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    network: List(Reference),
    organization: Option(Reference),
    participating_organization: Option(Reference),
    period: Option(Period),
    specialty: List(CodeableConcept),
    telecom: List(ContactPoint),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for ParameterDefinition Type: The parameters to the module. This collection specifies both the input and output parameters. Input parameters are provided by the caller as part of the $evaluate operation. Output parameters are included in the GuidanceResponse.
pub type ParameterDefinition {
  ParameterDefinition(
    documentation: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    max: Option(String),
    min: Option(Int),
    name: Option(String),
    profile: Option(String),
    type_: Option(String),
    use_: Option(String),
  )
}

/// This resource is a non-persisted resource used to pass information into and back from an [operation](operations.html). It has no other use, and there is no RESTful endpoint associated with it.
pub type Parameters {
  Parameters(
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    parameter: List(BackboneElement),
  )
}

/// Demographics and other administrative information about an individual or animal receiving care or other health-related services.
pub type Patient {
  Patient(
    active: Option(Bool),
    address: List(Address),
    birth_date: Option(String),
    communication: List(BackboneElement),
    contact: List(BackboneElement),
    contained: List(Resource),
    deceased_boolean: Option(Bool),
    deceased_date_time: Option(String),
    extension: List(Extension),
    gender: Option(String),
    general_practitioner: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    link: List(BackboneElement),
    managing_organization: Option(Reference),
    marital_status: Option(CodeableConcept),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    multiple_birth_boolean: Option(Bool),
    multiple_birth_integer: Option(Int),
    name: List(HumanName),
    photo: List(Attachment),
    telecom: List(ContactPoint),
    text: Option(Narrative),
  )
}

/// This resource provides the status of the payment for goods and services rendered, and the request and response resource references.
pub type PaymentNotice {
  PaymentNotice(
    amount: Option(Money),
    contained: List(Resource),
    created: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    payee: Option(Reference),
    payment: Option(Reference),
    payment_date: Option(String),
    payment_status: Option(CodeableConcept),
    provider: Option(Reference),
    recipient: Option(Reference),
    request: Option(Reference),
    response: Option(Reference),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// This resource provides the details including amount of a payment and allocates the payment items being paid.
pub type PaymentReconciliation {
  PaymentReconciliation(
    contained: List(Resource),
    created: Option(String),
    detail: List(BackboneElement),
    disposition: Option(String),
    extension: List(Extension),
    form_code: Option(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    outcome: Option(String),
    payment_amount: Option(Money),
    payment_date: Option(String),
    payment_identifier: Option(Identifier),
    payment_issuer: Option(Reference),
    period: Option(Period),
    process_note: List(BackboneElement),
    request: Option(Reference),
    requestor: Option(Reference),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for Period Type: A time period defined by a start and end date and optionally time.
pub type Period {
  Period(
    end: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    start: Option(String),
  )
}

/// Demographics and administrative information about a person independent of a specific health-related context.
pub type Person {
  Person(
    active: Option(Bool),
    address: List(Address),
    birth_date: Option(String),
    contained: List(Resource),
    extension: List(Extension),
    gender: Option(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    link: List(BackboneElement),
    managing_organization: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: List(HumanName),
    photo: Option(Attachment),
    telecom: List(ContactPoint),
    text: Option(Narrative),
  )
}

/// This resource allows for the definition of various types of plans as a sharable, consumable, and executable artifact. The resource is general enough to support the description of a broad range of clinical artifacts such as clinical decision support rules, order sets and protocols.
pub type PlanDefinition {
  PlanDefinition(
    action: List(BackboneElement),
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    goal: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    library: List(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Base StructureDefinition for Population Type: A populatioof people with some set of grouping criteria.
pub type Population {
  Population(
    age_codeable_concept: Option(CodeableConcept),
    age_range: Option(Range),
    extension: List(Extension),
    gender: Option(CodeableConcept),
    id: Option(Dynamic),
    modifier_extension: List(Extension),
    physiological_condition: Option(CodeableConcept),
    race: Option(CodeableConcept),
  )
}

/// A person who is directly or indirectly involved in the provisioning of healthcare.
pub type Practitioner {
  Practitioner(
    active: Option(Bool),
    address: List(Address),
    birth_date: Option(String),
    communication: List(CodeableConcept),
    contained: List(Resource),
    extension: List(Extension),
    gender: Option(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: List(HumanName),
    photo: List(Attachment),
    qualification: List(BackboneElement),
    telecom: List(ContactPoint),
    text: Option(Narrative),
  )
}

/// A specific set of Roles/Locations/specialties/services that a practitioner may perform at an organization for a period of time.
pub type PractitionerRole {
  PractitionerRole(
    active: Option(Bool),
    availability_exceptions: Option(String),
    available_time: List(BackboneElement),
    code: List(CodeableConcept),
    contained: List(Resource),
    endpoint: List(Reference),
    extension: List(Extension),
    healthcare_service: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    location: List(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    not_available: List(BackboneElement),
    organization: Option(Reference),
    period: Option(Period),
    practitioner: Option(Reference),
    specialty: List(CodeableConcept),
    telecom: List(ContactPoint),
    text: Option(Narrative),
  )
}

/// An action that is or was performed on or for a patient. This can be a physical intervention like an operation, or less invasive like long term services, counseling, or hypnotherapy.
pub type Procedure {
  Procedure(
    asserter: Option(Reference),
    based_on: List(Reference),
    body_site: List(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    complication: List(CodeableConcept),
    complication_detail: List(Reference),
    contained: List(Resource),
    encounter: Option(Reference),
    extension: List(Extension),
    focal_device: List(BackboneElement),
    follow_up: List(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    language: Option(String),
    location: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    outcome: Option(CodeableConcept),
    part_of: List(Reference),
    performed_age: Option(Age),
    performed_date_time: Option(String),
    performed_period: Option(Period),
    performed_range: Option(Range),
    performed_string: Option(String),
    performer: List(BackboneElement),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    recorder: Option(Reference),
    report: List(Reference),
    status: Option(String),
    status_reason: Option(CodeableConcept),
    subject: Option(Reference),
    text: Option(Narrative),
    used_code: List(CodeableConcept),
    used_reference: List(Reference),
  )
}

/// Base StructureDefinition for ProdCharacteristic Type: The marketing status describes the date when a medicinal product is actually put on the market or the date as of which it is no longer available.
pub type ProdCharacteristic {
  ProdCharacteristic(
    color: List(String),
    depth: Option(Quantity),
    extension: List(Extension),
    external_diameter: Option(Quantity),
    height: Option(Quantity),
    id: Option(Dynamic),
    image: List(Attachment),
    imprint: List(String),
    modifier_extension: List(Extension),
    nominal_volume: Option(Quantity),
    scoring: Option(CodeableConcept),
    shape: Option(String),
    weight: Option(Quantity),
    width: Option(Quantity),
  )
}

/// Base StructureDefinition for ProductShelfLife Type: The shelf-life and storage information for a medicinal product item or container can be described using this class.
pub type ProductShelfLife {
  ProductShelfLife(
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    modifier_extension: List(Extension),
    period: Option(Quantity),
    special_precautions_for_storage: List(CodeableConcept),
    type_: Option(CodeableConcept),
  )
}

/// Provenance of a resource is a record that describes entities and processes involved in producing and delivering or otherwise influencing that resource. Provenance provides a critical foundation for assessing authenticity, enabling trust, and allowing reproducibility. Provenance assertions are a form of contextual metadata and can themselves become important records with their own provenance. Provenance statement indicates clinical significance in terms of confidence in authenticity, reliability, and trustworthiness, integrity, and stage in lifecycle (e.g. Document Completion - has the artifact been legally authenticated), all of which may impact security, privacy, and trust policies.
pub type Provenance {
  Provenance(
    activity: Option(CodeableConcept),
    agent: List(BackboneElement),
    contained: List(Resource),
    entity: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    location: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    occurred_date_time: Option(String),
    occurred_period: Option(Period),
    policy: List(String),
    reason: List(CodeableConcept),
    recorded: Option(String),
    signature: List(Signature),
    target: List(Reference),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for Quantity Type: A measured amount (or an amount that can potentially be measured). Note that measured amounts include amounts that are not precisely quantified, including amounts involving arbitrary units and floating currencies.
pub type Quantity {
  Quantity(
    code: Option(String),
    comparator: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    system: Option(String),
    unit: Option(String),
    value: Option(Float),
  )
}

/// A structured set of questions intended to guide the collection of answers from end-users. Questionnaires provide detailed control over order, presentation, phraseology and grouping to allow coherent, consistent data collection.
pub type Questionnaire {
  Questionnaire(
    approval_date: Option(String),
    code: List(Coding),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    derived_from: List(String),
    description: Option(String),
    effective_period: Option(Period),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    item: List(BackboneElement),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    status: Option(String),
    subject_type: List(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// A structured set of questions and their answers. The questions are ordered and grouped into coherent subsets, corresponding to the structure of the grouping of the questionnaire being responded to.
pub type QuestionnaireResponse {
  QuestionnaireResponse(
    author: Option(Reference),
    authored: Option(String),
    based_on: List(Reference),
    contained: List(Resource),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    item: List(BackboneElement),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    part_of: List(Reference),
    questionnaire: Option(String),
    source: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for Range Type: A set of ordered Quantities defined by a low and high limit.
pub type Range {
  Range(
    extension: List(Extension),
    high: Option(Quantity),
    id: Option(Dynamic),
    low: Option(Quantity),
  )
}

/// Base StructureDefinition for Ratio Type: A relationship of two Quantity values - expressed as a numerator and a denominator.
pub type Ratio {
  Ratio(
    denominator: Option(Quantity),
    extension: List(Extension),
    id: Option(Dynamic),
    numerator: Option(Quantity),
  )
}

/// Base StructureDefinition for Reference Type: A reference from one resource to another.
pub type Reference {
  Reference(
    display: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    reference: Option(String),
    type_: Option(String),
  )
}

/// Base StructureDefinition for RelatedArtifact Type: Related artifacts such as additional documentation, justification, or bibliographic references.
pub type RelatedArtifact {
  RelatedArtifact(
    citation: Option(String),
    display: Option(String),
    document: Option(Attachment),
    extension: List(Extension),
    id: Option(Dynamic),
    label: Option(String),
    resource: Option(String),
    type_: Option(String),
    url: Option(String),
  )
}

/// Information about a person that is involved in the care for a patient, but who is not the target of healthcare, nor has a formal responsibility in the care process.
pub type RelatedPerson {
  RelatedPerson(
    active: Option(Bool),
    address: List(Address),
    birth_date: Option(String),
    communication: List(BackboneElement),
    contained: List(Resource),
    extension: List(Extension),
    gender: Option(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: List(HumanName),
    patient: Option(Reference),
    period: Option(Period),
    photo: List(Attachment),
    relationship: List(CodeableConcept),
    telecom: List(ContactPoint),
    text: Option(Narrative),
  )
}

/// Logical Model: A pattern to be followed by resources that represent a specific proposal, plan and/or order for some sort of action or service.
pub type Request {
  Request(
    authored_on: Option(String),
    based_on: List(Reference),
    code: Option(CodeableConcept),
    do_not_perform: Option(Bool),
    encounter: Option(Reference),
    group_identifier: Option(Identifier),
    identifier: List(Identifier),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    insurance: List(Reference),
    intent: Option(String),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    occurrence_timing: Option(Timing),
    performer: Option(Reference),
    performer_type: Option(CodeableConcept),
    priority: Option(String),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    relevant_history: List(Reference),
    replaces: List(Reference),
    reported_boolean: Option(Bool),
    reported_reference: Option(Reference),
    requester: Option(Reference),
    status: Option(String),
    status_reason: Option(CodeableConcept),
    subject: Option(Reference),
    supporting_info: List(Reference),
  )
}

/// A group of related requests that can be used to capture intended activities that have inter-dependencies such as "give this medication after that one".
pub type RequestGroup {
  RequestGroup(
    action: List(BackboneElement),
    author: Option(Reference),
    authored_on: Option(String),
    based_on: List(Reference),
    code: Option(CodeableConcept),
    contained: List(Resource),
    encounter: Option(Reference),
    extension: List(Extension),
    group_identifier: Option(Identifier),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    intent: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    priority: Option(String),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    replaces: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// The ResearchDefinition resource describes the conditional state (population and any exposures being compared within the population) and outcome (if specified) that the knowledge (evidence, assertion, recommendation) is about.
pub type ResearchDefinition {
  ResearchDefinition(
    approval_date: Option(String),
    author: List(ContactDetail),
    comment: List(String),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    exposure: Option(Reference),
    exposure_alternative: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    library: List(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    outcome: Option(Reference),
    population: Option(Reference),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    short_title: Option(String),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// The ResearchElementDefinition resource describes a "PICO" element that knowledge (evidence, assertion, recommendation) is about.
pub type ResearchElementDefinition {
  ResearchElementDefinition(
    approval_date: Option(String),
    author: List(ContactDetail),
    characteristic: List(BackboneElement),
    comment: List(String),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    library: List(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    short_title: Option(String),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(String),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    variable_type: Option(String),
    version: Option(String),
  )
}

/// A process where a researcher or organization plans and then executes a series of steps intended to increase the field of healthcare-related knowledge.  This includes studies of safety, efficacy, comparative effectiveness and other information about medications, devices, therapies and other interventional and investigative techniques.  A ResearchStudy involves the gathering of information about human or animal subjects.
pub type ResearchStudy {
  ResearchStudy(
    arm: List(BackboneElement),
    category: List(CodeableConcept),
    condition: List(CodeableConcept),
    contact: List(ContactDetail),
    contained: List(Resource),
    description: Option(String),
    enrollment: List(Reference),
    extension: List(Extension),
    focus: List(CodeableConcept),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    keyword: List(CodeableConcept),
    language: Option(String),
    location: List(CodeableConcept),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    objective: List(BackboneElement),
    part_of: List(Reference),
    period: Option(Period),
    phase: Option(CodeableConcept),
    primary_purpose_type: Option(CodeableConcept),
    principal_investigator: Option(Reference),
    protocol: List(Reference),
    reason_stopped: Option(CodeableConcept),
    related_artifact: List(RelatedArtifact),
    site: List(Reference),
    sponsor: Option(Reference),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
  )
}

/// A physical entity which is the primary unit of operational and/or administrative interest in a study.
pub type ResearchSubject {
  ResearchSubject(
    actual_arm: Option(String),
    assigned_arm: Option(String),
    consent: Option(Reference),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    individual: Option(Reference),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    period: Option(Period),
    status: Option(String),
    study: Option(Reference),
    text: Option(Narrative),
  )
}

/// This is the base resource type for everything.
pub type Resource {
  Resource(
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
  )
}

/// An assessment of the likely outcome(s) for a patient or other subject as well as the likelihood of each outcome.
pub type RiskAssessment {
  RiskAssessment(
    based_on: Option(Reference),
    basis: List(Reference),
    code: Option(CodeableConcept),
    condition: Option(Reference),
    contained: List(Resource),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    mitigation: Option(String),
    modifier_extension: List(Extension),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    parent: Option(Reference),
    performer: Option(Reference),
    prediction: List(BackboneElement),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// The RiskEvidenceSynthesis resource describes the likelihood of an outcome in a population plus exposure state where the risk estimate is derived from a combination of research studies.
pub type RiskEvidenceSynthesis {
  RiskEvidenceSynthesis(
    approval_date: Option(String),
    author: List(ContactDetail),
    certainty: List(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    exposure: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    note: List(Annotation),
    outcome: Option(Reference),
    population: Option(Reference),
    publisher: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    risk_estimate: Option(BackboneElement),
    sample_size: Option(BackboneElement),
    status: Option(String),
    study_type: Option(CodeableConcept),
    synthesis_type: Option(CodeableConcept),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Base StructureDefinition for SampledData Type: A series of measurements taken by a device, with upper and lower limits. There may be more than one dimension in the data.
pub type SampledData {
  SampledData(
    data: Option(String),
    dimensions: Option(Int),
    extension: List(Extension),
    factor: Option(Float),
    id: Option(Dynamic),
    lower_limit: Option(Float),
    origin: Option(Quantity),
    period: Option(Float),
    upper_limit: Option(Float),
  )
}

/// A container for slots of time that may be available for booking appointments.
pub type Schedule {
  Schedule(
    active: Option(Bool),
    actor: List(Reference),
    comment: Option(String),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    planning_horizon: Option(Period),
    service_category: List(CodeableConcept),
    service_type: List(CodeableConcept),
    specialty: List(CodeableConcept),
    text: Option(Narrative),
  )
}

/// A search parameter that defines a named search item that can be used to search/filter on a resource.
pub type SearchParameter {
  SearchParameter(
    base: List(String),
    chain: List(String),
    code: Option(String),
    comparator: List(String),
    component: List(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    date: Option(String),
    derived_from: Option(String),
    description: Option(String),
    experimental: Option(Bool),
    expression: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier: List(String),
    modifier_extension: List(Extension),
    multiple_and: Option(Bool),
    multiple_or: Option(Bool),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    status: Option(String),
    target: List(String),
    text: Option(Narrative),
    type_: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
    xpath: Option(String),
    xpath_usage: Option(String),
  )
}

/// A record of a request for service such as diagnostic investigations, treatments, or operations to be performed.
pub type ServiceRequest {
  ServiceRequest(
    as_needed_boolean: Option(Bool),
    as_needed_codeable_concept: Option(CodeableConcept),
    authored_on: Option(String),
    based_on: List(Reference),
    body_site: List(CodeableConcept),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    contained: List(Resource),
    do_not_perform: Option(Bool),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    insurance: List(Reference),
    intent: Option(String),
    language: Option(String),
    location_code: List(CodeableConcept),
    location_reference: List(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    occurrence_timing: Option(Timing),
    order_detail: List(CodeableConcept),
    patient_instruction: Option(String),
    performer: List(Reference),
    performer_type: Option(CodeableConcept),
    priority: Option(String),
    quantity_quantity: Option(Quantity),
    quantity_range: Option(Range),
    quantity_ratio: Option(Ratio),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    relevant_history: List(Reference),
    replaces: List(Reference),
    requester: Option(Reference),
    requisition: Option(Identifier),
    specimen: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    supporting_info: List(Reference),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for Signature Type: A signature along with supporting context. The signature may be a digital signature that is cryptographic in nature, or some other signature acceptable to the domain. This other signature may be as simple as a graphical image representing a hand-written signature, or a signature ceremony Different signature approaches have different utilities.
pub type Signature {
  Signature(
    data: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    on_behalf_of: Option(Reference),
    sig_format: Option(String),
    target_format: Option(String),
    type_: List(Coding),
    when: Option(String),
    who: Option(Reference),
  )
}

/// A fixed quantity (no comparator)
pub type SimpleQuantity {
  SimpleQuantity(
    code: Option(String),
    comparator: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    system: Option(String),
    unit: Option(String),
    value: Option(Float),
  )
}

/// A slot of time on a schedule that may be available for booking appointments.
pub type Slot {
  Slot(
    appointment_type: Option(CodeableConcept),
    comment: Option(String),
    contained: List(Resource),
    end: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    overbooked: Option(Bool),
    schedule: Option(Reference),
    service_category: List(CodeableConcept),
    service_type: List(CodeableConcept),
    specialty: List(CodeableConcept),
    start: Option(String),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// A sample to be used for analysis.
pub type Specimen {
  Specimen(
    accession_identifier: Option(Identifier),
    collection: Option(BackboneElement),
    condition: List(CodeableConcept),
    contained: List(Resource),
    container: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    parent: List(Reference),
    processing: List(BackboneElement),
    received_time: Option(String),
    request: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
  )
}

/// A kind of specimen with associated set of requirements.
pub type SpecimenDefinition {
  SpecimenDefinition(
    collection: List(CodeableConcept),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    patient_preparation: List(CodeableConcept),
    text: Option(Narrative),
    time_aspect: Option(String),
    type_collected: Option(CodeableConcept),
    type_tested: List(BackboneElement),
  )
}

/// A definition of a FHIR structure. This resource is used to describe the underlying resources, data types defined in FHIR, and also for describing extensions and constraints on resources and data types.
pub type StructureDefinition {
  StructureDefinition(
    abstract: Option(Bool),
    base_definition: Option(String),
    contact: List(ContactDetail),
    contained: List(Resource),
    context: List(BackboneElement),
    context_invariant: List(String),
    copyright: Option(String),
    date: Option(String),
    derivation: Option(String),
    description: Option(String),
    differential: Option(BackboneElement),
    experimental: Option(Bool),
    extension: List(Extension),
    fhir_version: Option(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    keyword: List(Coding),
    kind: Option(String),
    language: Option(String),
    mapping: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    snapshot: Option(BackboneElement),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
    type_: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// A Map of relationships between 2 structures that can be used to transform data.
pub type StructureMap {
  StructureMap(
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    group: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    import_: List(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    status: Option(String),
    structure: List(BackboneElement),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// The subscription resource is used to define a push-based subscription from a server to another system. Once a subscription is registered with the server, the server checks every resource that is created or updated, and if the resource matches the given criteria, it sends a message on the defined "channel" so that another system can take an appropriate action.
pub type Subscription {
  Subscription(
    channel: Option(BackboneElement),
    contact: List(ContactPoint),
    contained: List(Resource),
    criteria: Option(String),
    end: Option(String),
    error: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    reason: Option(String),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// A homogeneous material with a definite composition.
pub type Substance {
  Substance(
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    contained: List(Resource),
    description: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    ingredient: List(BackboneElement),
    instance: List(BackboneElement),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// Base StructureDefinition for SubstanceAmount Type: Chemical substances are a single substance type whose primary defining element is the molecular structure. Chemical substances shall be defined on the basis of their complete covalent molecular structure; the presence of a salt (counter-ion) and/or solvates (water, alcohols) is also captured. Purity, grade, physical form or particle size are not taken into account in the definition of a chemical substance or in the assignment of a Substance ID.
pub type SubstanceAmount {
  SubstanceAmount(
    amount_text: Option(String),
    amount_type: Option(CodeableConcept),
    amount_quantity: Option(Quantity),
    amount_range: Option(Range),
    amount_string: Option(String),
    extension: List(Extension),
    id: Option(Dynamic),
    modifier_extension: List(Extension),
    reference_range: Option(Element),
  )
}

/// Nucleic acids are defined by three distinct elements: the base, sugar and linkage. Individual substance/moiety IDs will be created for each of these elements. The nucleotide sequence will be always entered in the 5’-3’ direction.
pub type SubstanceNucleicAcid {
  SubstanceNucleicAcid(
    area_of_hybridisation: Option(String),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    number_of_subunits: Option(Int),
    oligo_nucleotide_type: Option(CodeableConcept),
    sequence_type: Option(CodeableConcept),
    subunit: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// Todo.
pub type SubstancePolymer {
  SubstancePolymer(
    class: Option(CodeableConcept),
    contained: List(Resource),
    copolymer_connectivity: List(CodeableConcept),
    extension: List(Extension),
    geometry: Option(CodeableConcept),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modification: List(String),
    modifier_extension: List(Extension),
    monomer_set: List(BackboneElement),
    repeat: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// A SubstanceProtein is defined as a single unit of a linear amino acid sequence, or a combination of subunits that are either covalently linked or have a defined invariant stoichiometric relationship. This includes all synthetic, recombinant and purified SubstanceProteins of defined sequence, whether the use is therapeutic or prophylactic. This set of elements will be used to describe albumins, coagulation factors, cytokines, growth factors, peptide/SubstanceProtein hormones, enzymes, toxins, toxoids, recombinant vaccines, and immunomodulators.
pub type SubstanceProtein {
  SubstanceProtein(
    contained: List(Resource),
    disulfide_linkage: List(String),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    number_of_subunits: Option(Int),
    sequence_type: Option(CodeableConcept),
    subunit: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// Todo.
pub type SubstanceReferenceInformation {
  SubstanceReferenceInformation(
    classification: List(BackboneElement),
    comment: Option(String),
    contained: List(Resource),
    extension: List(Extension),
    gene: List(BackboneElement),
    gene_element: List(BackboneElement),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    target: List(BackboneElement),
    text: Option(Narrative),
  )
}

/// Source material shall capture information on the taxonomic and anatomical origins as well as the fraction of a material that can result in or can be modified to form a substance. This set of data elements shall be used to define polymer substances isolated from biological matrices. Taxonomic and anatomical origins shall be described using a controlled vocabulary as required. This information is captured for naturally derived polymers ( . starch) and structurally diverse substances. For Organisms belonging to the Kingdom Plantae the Substance level defines the fresh material of a single species or infraspecies, the Herbal Drug and the Herbal preparation. For Herbal preparations, the fraction information will be captured at the Substance information level and additional information for herbal extracts will be captured at the Specified Substance Group 1 information level. See for further explanation the Substance Class: Structurally Diverse and the herbal annex.
pub type SubstanceSourceMaterial {
  SubstanceSourceMaterial(
    contained: List(Resource),
    country_of_origin: List(CodeableConcept),
    development_stage: Option(CodeableConcept),
    extension: List(Extension),
    fraction_description: List(BackboneElement),
    geographical_location: List(String),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    organism: Option(BackboneElement),
    organism_id: Option(Identifier),
    organism_name: Option(String),
    parent_substance_id: List(Identifier),
    parent_substance_name: List(String),
    part_description: List(BackboneElement),
    source_material_class: Option(CodeableConcept),
    source_material_state: Option(CodeableConcept),
    source_material_type: Option(CodeableConcept),
    text: Option(Narrative),
  )
}

/// The detailed description of a substance, typically at a level beyond what is used for prescribing.
pub type SubstanceSpecification {
  SubstanceSpecification(
    code: List(BackboneElement),
    comment: Option(String),
    contained: List(Resource),
    description: Option(String),
    domain: Option(CodeableConcept),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    moiety: List(BackboneElement),
    molecular_weight: List(Dynamic),
    name: List(BackboneElement),
    nucleic_acid: Option(Reference),
    polymer: Option(Reference),
    property: List(BackboneElement),
    protein: Option(Reference),
    reference_information: Option(Reference),
    relationship: List(BackboneElement),
    source: List(Reference),
    source_material: Option(Reference),
    status: Option(CodeableConcept),
    structure: Option(BackboneElement),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
  )
}

/// Record of delivery of what is supplied.
pub type SupplyDelivery {
  SupplyDelivery(
    based_on: List(Reference),
    contained: List(Resource),
    destination: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    occurrence_timing: Option(Timing),
    part_of: List(Reference),
    patient: Option(Reference),
    receiver: List(Reference),
    status: Option(String),
    supplied_item: Option(BackboneElement),
    supplier: Option(Reference),
    text: Option(Narrative),
    type_: Option(CodeableConcept),
  )
}

/// A record of a request for a medication, substance or device used in the healthcare setting.
pub type SupplyRequest {
  SupplyRequest(
    authored_on: Option(String),
    category: Option(CodeableConcept),
    contained: List(Resource),
    deliver_from: Option(Reference),
    deliver_to: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    item_codeable_concept: Option(CodeableConcept),
    item_reference: Option(Reference),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    occurrence_timing: Option(Timing),
    parameter: List(BackboneElement),
    priority: Option(String),
    quantity: Option(Quantity),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    requester: Option(Reference),
    status: Option(String),
    supplier: List(Reference),
    text: Option(Narrative),
  )
}

/// A task to be performed.
pub type Task {
  Task(
    authored_on: Option(String),
    based_on: List(Reference),
    business_status: Option(CodeableConcept),
    code: Option(CodeableConcept),
    contained: List(Resource),
    description: Option(String),
    encounter: Option(Reference),
    execution_period: Option(Period),
    extension: List(Extension),
    focus: Option(Reference),
    for: Option(Reference),
    group_identifier: Option(Identifier),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    input: List(BackboneElement),
    instantiates_canonical: Option(String),
    instantiates_uri: Option(String),
    insurance: List(Reference),
    intent: Option(String),
    language: Option(String),
    last_modified: Option(String),
    location: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    output: List(BackboneElement),
    owner: Option(Reference),
    part_of: List(Reference),
    performer_type: List(CodeableConcept),
    priority: Option(String),
    reason_code: Option(CodeableConcept),
    reason_reference: Option(Reference),
    relevant_history: List(Reference),
    requester: Option(Reference),
    restriction: Option(BackboneElement),
    status: Option(String),
    status_reason: Option(CodeableConcept),
    text: Option(Narrative),
  )
}

/// A TerminologyCapabilities resource documents a set of capabilities (behaviors) of a FHIR Terminology Server that may be used as a statement of actual server functionality or a statement of required or desired server implementation.
pub type TerminologyCapabilities {
  TerminologyCapabilities(
    closure: Option(BackboneElement),
    code_search: Option(String),
    code_system: List(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    expansion: Option(BackboneElement),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    implementation: Option(BackboneElement),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    kind: Option(String),
    language: Option(String),
    locked_date: Option(Bool),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    software: Option(BackboneElement),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
    translation: Option(BackboneElement),
    url: Option(String),
    use_context: List(UsageContext),
    validate_code: Option(BackboneElement),
    version: Option(String),
  )
}

/// A summary of information based on the results of executing a TestScript.
pub type TestReport {
  TestReport(
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    participant: List(BackboneElement),
    result: Option(String),
    score: Option(Float),
    setup: Option(BackboneElement),
    status: Option(String),
    teardown: Option(BackboneElement),
    test_: List(BackboneElement),
    test_script: Option(Reference),
    tester: Option(String),
    text: Option(Narrative),
  )
}

/// A structured set of tests against a FHIR server or client implementation to determine compliance against the FHIR specification.
pub type TestScript {
  TestScript(
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    destination: List(BackboneElement),
    experimental: Option(Bool),
    extension: List(Extension),
    fixture: List(BackboneElement),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    metadata: Option(BackboneElement),
    modifier_extension: List(Extension),
    name: Option(String),
    origin: List(BackboneElement),
    profile: List(Reference),
    publisher: Option(String),
    purpose: Option(String),
    setup: Option(BackboneElement),
    status: Option(String),
    teardown: Option(BackboneElement),
    test_: List(BackboneElement),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    variable: List(BackboneElement),
    version: Option(String),
  )
}

/// Base StructureDefinition for Timing Type: Specifies an event that may occur multiple times. Timing schedules are used to record when things are planned, expected or requested to occur. The most common usage is in dosage instructions for medications. They are also used when planning care of various kinds, and may be used for reporting the schedule to which past regular activities were carried out.
pub type Timing {
  Timing(
    code: Option(CodeableConcept),
    event: List(String),
    extension: List(Extension),
    id: Option(Dynamic),
    modifier_extension: List(Extension),
    repeat: Option(Element),
  )
}

/// Base StructureDefinition for TriggerDefinition Type: A description of a triggering event. Triggering events can be named events, data events, or periodic, as determined by the type element.
pub type TriggerDefinition {
  TriggerDefinition(
    condition: Option(Expression),
    data: List(DataRequirement),
    extension: List(Extension),
    id: Option(Dynamic),
    name: Option(String),
    timing_date: Option(String),
    timing_date_time: Option(String),
    timing_reference: Option(Reference),
    timing_timing: Option(Timing),
    type_: Option(String),
  )
}

/// Base StructureDefinition for UsageContext Type: Specifies clinical/business/etc. metadata that can be used to retrieve, index and/or categorize an artifact. This metadata can either be specific to the applicable population (e.g., age category, DRG) or the specific context of care (e.g., venue, care setting, provider of care).
pub type UsageContext {
  UsageContext(
    code: Option(Coding),
    extension: List(Extension),
    id: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_reference: Option(Reference),
  )
}

/// A ValueSet resource instance specifies a set of codes drawn from one or more code systems, intended for use in a particular context. Value sets link between [[[CodeSystem]]] definitions and their use in [coded elements](terminologies.html).
pub type ValueSet {
  ValueSet(
    compose: Option(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    expansion: Option(BackboneElement),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    immutable: Option(Bool),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Describes validation requirements, source(s), status and dates for one or more elements.
pub type VerificationResult {
  VerificationResult(
    attestation: Option(BackboneElement),
    contained: List(Resource),
    extension: List(Extension),
    failure_action: Option(CodeableConcept),
    frequency: Option(Timing),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    last_performed: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    need: Option(CodeableConcept),
    next_scheduled: Option(String),
    primary_source: List(BackboneElement),
    status: Option(String),
    status_date: Option(String),
    target: List(Reference),
    target_location: List(String),
    text: Option(Narrative),
    validation_process: List(CodeableConcept),
    validation_type: Option(CodeableConcept),
    validator: List(BackboneElement),
  )
}

/// An authorization for the provision of glasses and/or contact lenses to a patient.
pub type VisionPrescription {
  VisionPrescription(
    contained: List(Resource),
    created: Option(String),
    date_written: Option(String),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    lens_specification: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    patient: Option(Reference),
    prescriber: Option(Reference),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// Enforces an actual group, rather than a definitional group
pub type ActualGroup {
  ActualGroup(
    active: Option(Bool),
    actual: Option(Bool),
    characteristic: Option(BackboneElement),
    code: Option(CodeableConcept),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    managing_entity: Option(Reference),
    member: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    quantity: Option(Int),
    text: Option(Narrative),
    type_: Option(String),
  )
}

/// The date on which the existence of the AllergyIntolerance was first asserted or acknowledged.
pub type AssertedDate {
  AssertedDate(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date_time: Option(String),
  )
}

/// Statement about the degree of clinical certainty that the specific substance was the cause of the manifestation in this reaction event.
pub type Certainty {
  Certainty(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// A code capturing the explanation of why the allergy or intolerance has been refuted. Should be specified only if the status is refuted.
pub type ReasonRefuted {
  ReasonRefuted(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The estimated patient age at which the allergy or intolerance resolved. Should be specified only if the status is resolved.
pub type ResolutionAge {
  ResolutionAge(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_age: Option(Age),
  )
}

/// A complex extension allowing structured capture of the exposure risk of the patient for an adverse reaction (allergy or intolerance) to the specified substance/product.
pub type SubstanceExposureRisk {
  SubstanceExposureRisk(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// An Accession Number associated with this participant object.
pub type Accession {
  Accession(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_identifier: Option(Identifier),
  )
}

/// True or False indicating whether all patient identifying information was removed from the data.
pub type Anonymized {
  Anonymized(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// True or False indicating whether the data was encrypted.
pub type Encrypted {
  Encrypted(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Th SOP Instance UID values.
pub type Instance {
  Instance(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_identifier: Option(Identifier),
  )
}

/// An MPPS Instance UID associated with this entity.
pub type MPPS {
  MPPS(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_identifier: Option(Identifier),
  )
}

/// The Number of SOP Instances referred to by this entity.
pub type NumberOfInstances {
  NumberOfInstances(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// A Study Instance ID, which may be used when the Entity type is not (110180, DCM, "Study Instance UID").
pub type ParticipantObjectContainsStudy {
  ParticipantObjectContainsStudy(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_identifier: Option(Identifier),
  )
}

/// Required if ParticipantObjectIDTypeCode is (110180, DCM, "Study Instance UID") and any of the optional fields (AccessionNumber, ContainsMPPS, NumberOfInstances, ContainsSOPInstances,Encrypted,Anonymized) are present in this Participant Object. May be present if ParticipantObjectIDTypeCode is (110180, DCM, "Study Instance UID") even though none of the optional fields are present.
pub type SOPClass {
  SOPClass(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// FHIR Body Mass Index (BMI) Profile
pub type ObservationBmi {
  ObservationBmi(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value: Option(Quantity),
  )
}

/// Record details about the anatomical location of a specimen or body part. This resource may be used when a coded concept does not provide the necessary detail needed for the use case.
pub type BodyStructureReference {
  BodyStructureReference(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// FHIR Body Height Profile
pub type ObservationBodyheight {
  ObservationBodyheight(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value: Option(Quantity),
  )
}

/// FHIR Body Temperature Profile
pub type ObservationBodytemp {
  ObservationBodytemp(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value: Option(Quantity),
  )
}

/// FHIR Body Weight Profile
pub type ObservationBodyweight {
  ObservationBodyweight(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value: Option(Quantity),
  )
}

/// FHIR Blood Pressure Profile
pub type ObservationBp {
  ObservationBp(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: Option(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value_quantity: Option(Quantity),
  )
}

/// Defines the level of expectation associated with a given system capability.
pub type Expectation {
  Expectation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// If set to true, indicates that support for the specified behavior would make a system non-conformant with the specification.
pub type Prohibited {
  Prohibited(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// This extension defines a possible search parameter combination,  by listing a set of search parameters and indicating whether they are required or optional. If a search combination is specified, clients should expect that they must submit a search that meets one of the required combinations or the search will be unsuccessful. If multiple search parameter combinations are specified, a client may pick between them, and supply the minimal required parameters for any of the combinations.
pub type SearchParameterCombination {
  SearchParameterCombination(
    extension: List(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// A code system that is supported by the system that is not defined in a value set resource.
pub type SupportedSystem {
  SupportedSystem(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Where the server provides its web socket end-point.
pub type Websocket {
  Websocket(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Human-friendly name for the activity.
pub type ActivityTitle {
  ActivityTitle(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A set of resources composed into a single coherent clinical statement with clinical attestation
pub type ProfileForCatalog {
  ProfileForCatalog(
    attester: List(BackboneElement),
    author: List(Reference),
    category: Option(CodeableConcept),
    confidentiality: Option(String),
    contained: List(Resource),
    custodian: Option(Reference),
    date: Option(String),
    encounter: Option(Reference),
    event: List(BackboneElement),
    extension: Option(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    relates_to: List(BackboneElement),
    section: List(BackboneElement),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    title: Option(String),
    type_: Option(CodeableConcept),
  )
}

/// Defines a GuidanceResponse that represents the response container for a CDS Hooks response
pub type CDSHooksGuidanceResponse {
  CDSHooksGuidanceResponse(
    contained: List(Resource),
    data_requirement: List(DataRequirement),
    encounter: Option(Reference),
    evaluation_message: List(Reference),
    extension: Option(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    module_uri: Option(String),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    output_parameters: Option(Reference),
    performer: Option(Reference),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    request_identifier: Option(Identifier),
    result: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// Defines a RequestGroup that can represent a CDS Hooks response
pub type CDSHooksRequestGroup {
  CDSHooksRequestGroup(
    action: List(BackboneElement),
    author: Option(Reference),
    authored_on: Option(String),
    based_on: List(Reference),
    code: Option(CodeableConcept),
    contained: List(Resource),
    encounter: Option(Reference),
    extension: List(Extension),
    group_identifier: Option(Identifier),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: List(String),
    instantiates_uri: Option(String),
    intent: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    priority: Option(String),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    replaces: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// Defines a PlanDefinition that implements the behavior for a CDS Hooks service
pub type CDSHooksServicePlanDefinition {
  CDSHooksServicePlanDefinition(
    action: List(BackboneElement),
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: Option(Extension),
    goal: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    library: List(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Describes how the lab report is used for a standard Lipid Profile - Cholesterol, Triglyceride and Cholesterol fractions. Uses LOINC codes
pub type ExampleLipidProfile {
  ExampleLipidProfile(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: Option(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_instant: Option(String),
    effective_period: Option(Period),
    effective_timing: Option(Timing),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: Option(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: Option(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: Option(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value: Option(Quantity),
  )
}

/// The Clinical Document profile constrains Composition to specify a clinical document (matching CDA). 
/// 
/// The base Composition is a general resource for compositions or documents about any kind of subject that might be encountered in healthcare including such things as guidelines, medicines, etc. A clinical document is focused on documents related to the provision of care process, where the subject is a patient, a group of patients, or a closely related concept. A clinical document has additional requirements around confidentiality that do not apply in the same way to other kinds of documents.
pub type ClinicalDocument {
  ClinicalDocument(
    attester: List(BackboneElement),
    author: List(Reference),
    category: List(CodeableConcept),
    confidentiality: Option(String),
    contained: List(Resource),
    custodian: Option(Reference),
    date: Option(String),
    encounter: Option(Reference),
    event: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: Option(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    relates_to: List(BackboneElement),
    section: List(BackboneElement),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    title: Option(String),
    type_: Option(CodeableConcept),
  )
}

/// An additional code that may be used to represent the concept.
pub type Alternate {
  Alternate(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// User or Org actually involved in creating the value set content.
pub type Author {
  Author(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A comment that explains how this code is used in this context (where the value set is expected to be used).
pub type ConceptComments {
  ConceptComments(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Identifies the relative order in which concepts within the value set should be presented to a user.
pub type ConceptOrder {
  ConceptOrder(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// This is the first date-time when the value set version becomes active, so this value is present on Inactive value set versions as well. The start Date_time is expected to be as of 0001 UTC of the Effective Date.
pub type EffectiveDate {
  EffectiveDate(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date: Option(String),
  )
}

/// The date when the value set version is no longer expected to be used to create new content. This is the first date-time when the value set version becomes Inactive, so this value MUST present on all Inactive value set versions. The start Date_time is expected to be as of 0001 UTC of the Expiration Date.
pub type ExpirationDate {
  ExpirationDate(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date: Option(String),
  )
}

/// Information on changes made to the Value Set Definition over time, and also has a contained audit trail of all such changes.
pub type History {
  History(
    extension: List(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Word or words used in an information retrieval system to indicate the content of the value set.
pub type KeyWord {
  KeyWord(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The label to list in front of a code when presenting a list of possible values in a questionnaire-like fashion.
pub type Label {
  Label(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A reference to a concept map that is relevant for the interpretation of this value set.
pub type Map {
  Map(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
  )
}

/// Human readable names for the codesystem.
pub type OtherName {
  OtherName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// A code that replaces this - use this code instead.
pub type Replacedby {
  Replacedby(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_coding: Option(Coding),
  )
}

/// This text is intended to act as a citation to work done elsewhere that is not part of the current stewarding process where the referenced source is in some way a basis of the current value set definition.
pub type SourceReference {
  SourceReference(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Indicates an authoritative source for performing value set expansions.
pub type TrustedExpansion {
  TrustedExpansion(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Consumers of the value set and the implementations, projects or standards that the author has utilized the value set in.
pub type Usage {
  Usage(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// An extra warning about the correct use of the value set.
pub type Warning {
  Warning(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_markdown: Option(String),
  )
}

/// Workflow Status is used to represent details of the value set development process while the value set has an Activity Status of Preliminary. The development of a value set often follows a formal workflow process from initiation to completion, and this element carries the state variable for this state machine. The assumption is that when first created a value set would have a workflow state of Draft. Additional workflow states may be used.
pub type WorkflowStatus {
  WorkflowStatus(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The SNOMED CT Description ID for the display.
pub type Sctdescid {
  Sctdescid(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_id: Option(String),
  )
}

/// Location where the information being requested to be communicated happened.
pub type InitiatingLocation {
  InitiatingLocation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Carries additional confidentiality codes beyond the base fixed code specified in the CDA document.
pub type OtherConfidentiality {
  OtherConfidentiality(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_coding: Option(Coding),
  )
}

/// Version specific identifier for the composition, assigned when each version is created/updated.
pub type VersionNumber {
  VersionNumber(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Specifies that the section has a different subject that the Composition, or it's container section.
pub type SectionSubject {
  SectionSubject(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Defines a computable PlanDefinition that specifies a single library and requires all expressions referenced from the PlanDefinition to be definitions in that single library
pub type ComputablePlanDefinition {
  ComputablePlanDefinition(
    action: List(BackboneElement),
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    goal: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    library: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Set to true if the concept map can be safely intepreted in reversse.
pub type Bidirectional {
  Bidirectional(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Further conditions, problems, diagnoses, procedures or events or the substance that caused/triggered this Condition.
pub type DueTo {
  DueTo(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
    value_reference: Option(Reference),
  )
}

/// Further conditions, problems, diagnoses, procedures or events or the substance that preceded this Condition.
pub type OccurredFollowing {
  OccurredFollowing(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
    value_reference: Option(Reference),
  )
}

/// A result of the condition. The "Cause of death" for a patient is typically captured as an Observation.  The "outcome" doesn't imply causality.  Some outcomes might not be assessable until the condition.clinicalStatus is no longer active.
pub type Outcome {
  Outcome(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// This condition has an unspecified relationship with another condition.
pub type Related {
  Related(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Identifies what potential diagnoses have been ruled out for this condition.
pub type RuledOut {
  RuledOut(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Endpoint for sending Disclosure notifications in the form of FHIR AuditEvent records.
pub type NotificationEndpoint {
  NotificationEndpoint(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Any person/thing who transcribed the consent into the system.
pub type Transcriber {
  Transcriber(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Any witness to the consent.
pub type Witness {
  Witness(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// The area/zone/city code that, in some areas, may be omitted when dialing locally within the zone. This extension is used when a system wishes to designate specific parts of a phone number (and potentially place constraints on which components must be present and how they're filled in).
pub type Area {
  Area(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The country code as defined by the ITU. This extension is used when a system wishes to designate specific parts of a phone number (and potentially place constraints on which components must be present and how they're filled in).
pub type Country {
  Country(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The local number that must be dialed to connect within the area/city/zone. This extension is used when a system wishes to designate specific parts of a phone number (and potentially place constraints on which components must be present and how they're filled in).
pub type Local {
  Local(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The name of an expression in a referenced library that determines a calculated value.
pub type CalculatedValue {
  CalculatedValue(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Specifies the URI of a CDS Hooks service that uses this PlanDefinition as its implementation.
pub type CdsHooksEndpoint {
  CdsHooksEndpoint(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// A bibliographic citation for the related resource. This text SHOULD be formatted according to an accepted citation format.
pub type Citation {
  Citation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The class of encounter (inpatient, outpatient, etc.).
pub type EncounterClass {
  EncounterClass(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The type of the encounter.
pub type EncounterType {
  EncounterType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The name of an expression in a referenced library that determines an initial value.
pub type InitialValue {
  InitialValue(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The organization initiating the request.
pub type InitiatingOrganization {
  InitiatingOrganization(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// The person initiating the request.
pub type InitiatingPerson {
  InitiatingPerson(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// The measure criteria that resulted in the resource being included in a particular evaluatedResources bundle.
pub type MeasureInfo {
  MeasureInfo(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// The quality of the evidence described. The code system used specifies the quality scale used to grade this evidence source while the code specifies the actual quality score (represented as a coded value) associated with the evidence.
pub type QualityOfEvidence {
  QualityOfEvidence(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// A questionnaire with the ability to specify behavior associated with questions or groups of questions
pub type CQFQuestionnaire {
  CQFQuestionnaire(
    approval_date: Option(String),
    code: List(Coding),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    derived_from: List(String),
    description: Option(String),
    effective_period: Option(Period),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    item: List(BackboneElement),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    status: Option(String),
    subject_type: List(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// The organization that will receive the response.
pub type ReceivingOrganization {
  ReceivingOrganization(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// The person in the receiving organization that will receive the response.
pub type ReceivingPerson {
  ReceivingPerson(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Preferred language of the person that will consume the content.
pub type RecipientLanguage {
  RecipientLanguage(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The type of individual that will consume the response content. This may be different from the requesting user type (e.g. if a clinician is getting disease management guidance for provision to a patient). E.g. patient, healthcare provider or specific type of healthcare provider (physician, nurse, etc.).
pub type RecipientType {
  RecipientType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// A date/time value that is determined based on a duration offset from a target event.
pub type RelativeDateTime {
  RelativeDateTime(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// The strength of the recommendation assigned to this reference. The code system used specifies the rating scale used to rate this recommendation while the code specifies the actual recommendation rating (represented as a coded value) associated with this recommendation.
pub type StrengthOfRecommendation {
  StrengthOfRecommendation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Preferred language of the person using the system.
pub type SystemUserLanguage {
  SystemUserLanguage(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The task the system user is performing, e.g. laboratory results review, medication list review, etc. This information can be used to tailor decision support outputs, such as recommended information resources.
pub type SystemUserTaskContext {
  SystemUserTaskContext(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The type of user initiating the request, e.g. patient, healthcare provider, or specific type of healthcare provider (physician, nurse, etc.).
pub type SystemUserType {
  SystemUserType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Represents a CQL logic library
pub type CQLLibrary {
  CQLLibrary(
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    content: List(Attachment),
    copyright: Option(String),
    data_requirement: List(DataRequirement),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    parameter: List(ParameterDefinition),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// The period in which the catalog is valid.
pub type ValidityPeriod {
  ValidityPeriod(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date_time: Option(String),
  )
}

/// Provides a reason why the expected value or elements in the element that is extended are missing.
pub type DataAbsentReason {
  DataAbsentReason(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Information captured by the author/maintainer of the questionnaire for development purposes, not intended to be seen by users.
pub type DesignNote {
  DesignNote(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_markdown: Option(String),
  )
}

/// Codes to represent the functional status of a device implanted in a patient.  Both overall device status and an implant status need to be considered. The implant status should only be used when the [device status](device-definitions.html#Device.status) is `active `.
pub type ImplantStatus {
  ImplantStatus(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// This profile describes the direct or derived, qualitative or quantitative physiological measurement, setting, or calculation data produced by a medical device or a device component.
pub type DeviceMetricObservationProfile {
  DeviceMetricObservationProfile(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: Option(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: Option(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value_codeable_concept: Option(CodeableConcept),
    value_date_time: Option(String),
    value_period: Option(Period),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_sampled_data: Option(SampledData),
    value_string: Option(String),
    value_time: Option(String),
  )
}

/// Simple concise instructions to be read by the patient.  For example  “twice a day” rather than “BID.”.
pub type PatientInstruction {
  PatientInstruction(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// The supplements or provides additional information for the target report.
pub type AddendumOf {
  AddendumOf(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// The report references related ("sibling") reports.
pub type Extends {
  Extends(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Facility location where this report was prepared.
pub type LocationPerformed {
  LocationPerformed(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// The report replaces the target resource.  For example, when a final anatomic pathology report replaces a preliminary anatomic pathology report replaces  where the subsequent observation of case and report  may be on more or different material (specimen).  Note that  this is not same concept as` DiagnosticReport.status`  = preliminary of final, but industry definition of preliminary and final.
pub type Replaces {
  Replaces(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Provides a link to an assessment of prognosis or risk as informed by the diagnostic results (For example, genetic results and possibly by patient genetic family history information).  This extension is used when need RiskAssessment as an alternate choice  for `Observation.hasMember` or `DiagnosticReport.result`.
pub type Risk {
  Risk(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// A summary report that points to subordinate target reports.
pub type SummaryOf {
  SummaryOf(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Describes how the DiagnosticReport resource is used to report structured genetic test results
pub type DiagnosticReportGenetics {
  DiagnosticReportGenetics(
    based_on: List(Reference),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    conclusion: Option(String),
    conclusion_code: Option(CodeableConcept),
    contained: List(Resource),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    imaging_study: List(Reference),
    implicit_rules: Option(String),
    issued: Option(String),
    language: Option(String),
    media: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    performer: List(Reference),
    presented_form: List(Attachment),
    result: List(Reference),
    results_interpreter: List(Reference),
    specimen: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// The title or other name to display when referencing a resource by canonical URL.
pub type DisplayName {
  DisplayName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Defines the elements to be supported within the AuditEvent resource in order to conform with the Electronic Health Record System Functional Model Record Lifecycle Event standard
pub type EHRSFMRecordLifecycleEventAuditEvent {
  EHRSFMRecordLifecycleEventAuditEvent(
    action: Option(String),
    agent: List(BackboneElement),
    contained: List(Resource),
    entity: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    outcome: Option(String),
    outcome_desc: Option(String),
    period: Option(Period),
    purpose_of_event: List(CodeableConcept),
    recorded: Option(String),
    source: Option(BackboneElement),
    subtype: List(Coding),
    text: Option(Narrative),
    type_: Option(Coding),
  )
}

/// Defines the elements to be supported within the Provenance resource in order to conform with the Electronic Health Record System Functional Model Record Lifecycle Event standard
pub type EHRSFMRecordLifecycleEventProvenance {
  EHRSFMRecordLifecycleEventProvenance(
    activity: Option(CodeableConcept),
    agent: List(BackboneElement),
    contained: List(Resource),
    entity: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    location: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    occurred_date_time: Option(String),
    occurred_period: Option(Period),
    policy: List(String),
    reason: List(CodeableConcept),
    recorded: Option(String),
    signature: List(Signature),
    target: List(Reference),
    text: Option(Narrative),
  )
}

/// Identifies the units of measure in which the element should be captured or expressed.
pub type AllowedUnits {
  AllowedUnits(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Mark that an invariant represents 'best practice' rule - a rule that implementers may choose to enforce at error level in some or all circumstances.
pub type Bestpractice {
  Bestpractice(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Explains why an invariant is labelled as a best practice invariant.
pub type BestpracticeExplanation {
  BestpracticeExplanation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_markdown: Option(String),
  )
}

/// A name that can be used for code generation when generating named enumerations for the binding.
pub type BindingName {
  BindingName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Identifies how the ElementDefinition data type is used when it appears within a data element
pub type DataElementConstraintOnElementDefinitionDataType {
  DataElementConstraintOnElementDefinitionDataType(
    alias: List(String),
    base: Option(Element),
    binding: Option(Element),
    code: List(Coding),
    comment: Option(String),
    condition: List(String),
    constraint: List(Element),
    content_reference: Option(String),
    default_value_address: Option(Address),
    default_value_age: Option(Age),
    default_value_annotation: Option(Annotation),
    default_value_attachment: Option(Attachment),
    default_value_base64binary: Option(String),
    default_value_boolean: Option(Bool),
    default_value_canonical: Option(String),
    default_value_code: Option(String),
    default_value_codeable_concept: Option(CodeableConcept),
    default_value_coding: Option(Coding),
    default_value_contact_detail: Option(ContactDetail),
    default_value_contact_point: Option(ContactPoint),
    default_value_contributor: Option(Contributor),
    default_value_count: Option(Count),
    default_value_data_requirement: Option(DataRequirement),
    default_value_date: Option(String),
    default_value_date_time: Option(String),
    default_value_decimal: Option(Float),
    default_value_distance: Option(Distance),
    default_value_dosage: Option(Dosage),
    default_value_duration: Option(Duration),
    default_value_expression: Option(Expression),
    default_value_human_name: Option(HumanName),
    default_value_id: Option(String),
    default_value_identifier: Option(Identifier),
    default_value_instant: Option(String),
    default_value_integer: Option(Int),
    default_value_markdown: Option(String),
    default_value_meta: Option(Meta),
    default_value_money: Option(Money),
    default_value_oid: Option(String),
    default_value_parameter_definition: Option(ParameterDefinition),
    default_value_period: Option(Period),
    default_value_positive_int: Option(Int),
    default_value_quantity: Option(Quantity),
    default_value_range: Option(Range),
    default_value_ratio: Option(Ratio),
    default_value_reference: Option(Reference),
    default_value_related_artifact: Option(RelatedArtifact),
    default_value_sampled_data: Option(SampledData),
    default_value_signature: Option(Signature),
    default_value_string: Option(String),
    default_value_time: Option(String),
    default_value_timing: Option(Timing),
    default_value_trigger_definition: Option(TriggerDefinition),
    default_value_unsigned_int: Option(Int),
    default_value_uri: Option(String),
    default_value_url: Option(String),
    default_value_usage_context: Option(UsageContext),
    default_value_uuid: Option(String),
    definition: Option(String),
    example: List(Element),
    extension: Option(Extension),
    fixed_address: Option(Address),
    fixed_age: Option(Age),
    fixed_annotation: Option(Annotation),
    fixed_attachment: Option(Attachment),
    fixed_base64binary: Option(String),
    fixed_boolean: Option(Bool),
    fixed_canonical: Option(String),
    fixed_code: Option(String),
    fixed_codeable_concept: Option(CodeableConcept),
    fixed_coding: Option(Coding),
    fixed_contact_detail: Option(ContactDetail),
    fixed_contact_point: Option(ContactPoint),
    fixed_contributor: Option(Contributor),
    fixed_count: Option(Count),
    fixed_data_requirement: Option(DataRequirement),
    fixed_date: Option(String),
    fixed_date_time: Option(String),
    fixed_decimal: Option(Float),
    fixed_distance: Option(Distance),
    fixed_dosage: Option(Dosage),
    fixed_duration: Option(Duration),
    fixed_expression: Option(Expression),
    fixed_human_name: Option(HumanName),
    fixed_id: Option(String),
    fixed_identifier: Option(Identifier),
    fixed_instant: Option(String),
    fixed_integer: Option(Int),
    fixed_markdown: Option(String),
    fixed_meta: Option(Meta),
    fixed_money: Option(Money),
    fixed_oid: Option(String),
    fixed_parameter_definition: Option(ParameterDefinition),
    fixed_period: Option(Period),
    fixed_positive_int: Option(Int),
    fixed_quantity: Option(Quantity),
    fixed_range: Option(Range),
    fixed_ratio: Option(Ratio),
    fixed_reference: Option(Reference),
    fixed_related_artifact: Option(RelatedArtifact),
    fixed_sampled_data: Option(SampledData),
    fixed_signature: Option(Signature),
    fixed_string: Option(String),
    fixed_time: Option(String),
    fixed_timing: Option(Timing),
    fixed_trigger_definition: Option(TriggerDefinition),
    fixed_unsigned_int: Option(Int),
    fixed_uri: Option(String),
    fixed_url: Option(String),
    fixed_usage_context: Option(UsageContext),
    fixed_uuid: Option(String),
    id: Option(Dynamic),
    is_modifier: Option(Bool),
    is_modifier_reason: Option(String),
    is_summary: Option(Bool),
    label: Option(String),
    mapping: List(Element),
    max: Option(String),
    max_length: Option(Int),
    max_value_date: Option(String),
    max_value_date_time: Option(String),
    max_value_decimal: Option(Float),
    max_value_instant: Option(String),
    max_value_integer: Option(Int),
    max_value_positive_int: Option(Int),
    max_value_quantity: Option(Quantity),
    max_value_time: Option(String),
    max_value_unsigned_int: Option(Int),
    meaning_when_missing: Option(String),
    min: Option(Int),
    min_value_date: Option(String),
    min_value_date_time: Option(String),
    min_value_decimal: Option(Float),
    min_value_instant: Option(String),
    min_value_integer: Option(Int),
    min_value_positive_int: Option(Int),
    min_value_quantity: Option(Quantity),
    min_value_time: Option(String),
    min_value_unsigned_int: Option(Int),
    modifier_extension: List(Extension),
    must_support: Option(Bool),
    order_meaning: Option(String),
    path: Option(String),
    pattern_address: Option(Address),
    pattern_age: Option(Age),
    pattern_annotation: Option(Annotation),
    pattern_attachment: Option(Attachment),
    pattern_base64binary: Option(String),
    pattern_boolean: Option(Bool),
    pattern_canonical: Option(String),
    pattern_code: Option(String),
    pattern_codeable_concept: Option(CodeableConcept),
    pattern_coding: Option(Coding),
    pattern_contact_detail: Option(ContactDetail),
    pattern_contact_point: Option(ContactPoint),
    pattern_contributor: Option(Contributor),
    pattern_count: Option(Count),
    pattern_data_requirement: Option(DataRequirement),
    pattern_date: Option(String),
    pattern_date_time: Option(String),
    pattern_decimal: Option(Float),
    pattern_distance: Option(Distance),
    pattern_dosage: Option(Dosage),
    pattern_duration: Option(Duration),
    pattern_expression: Option(Expression),
    pattern_human_name: Option(HumanName),
    pattern_id: Option(String),
    pattern_identifier: Option(Identifier),
    pattern_instant: Option(String),
    pattern_integer: Option(Int),
    pattern_markdown: Option(String),
    pattern_meta: Option(Meta),
    pattern_money: Option(Money),
    pattern_oid: Option(String),
    pattern_parameter_definition: Option(ParameterDefinition),
    pattern_period: Option(Period),
    pattern_positive_int: Option(Int),
    pattern_quantity: Option(Quantity),
    pattern_range: Option(Range),
    pattern_ratio: Option(Ratio),
    pattern_reference: Option(Reference),
    pattern_related_artifact: Option(RelatedArtifact),
    pattern_sampled_data: Option(SampledData),
    pattern_signature: Option(Signature),
    pattern_string: Option(String),
    pattern_time: Option(String),
    pattern_timing: Option(Timing),
    pattern_trigger_definition: Option(TriggerDefinition),
    pattern_unsigned_int: Option(Int),
    pattern_uri: Option(String),
    pattern_url: Option(String),
    pattern_usage_context: Option(UsageContext),
    pattern_uuid: Option(String),
    representation: Option(String),
    requirements: Option(String),
    short: Option(String),
    slice_is_constraining: Option(Bool),
    slice_name: Option(String),
    slicing: Option(Element),
    type_: List(Element),
  )
}

/// The level of equivalence between the element containing the mapping and the element mapped to.
pub type Equivalence {
  Equivalence(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// A reference to an extensible value set specified in a parent profie in order to allow a conformance checking tool to validate that a code not in the extensible value set of the profile is not violating rules defined by parent profile bindings.
pub type InheritedExtensibleValueSet {
  InheritedExtensibleValueSet(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
    value_uri: Option(String),
  )
}

/// Whether the binding is used on multiple resources, or only on this resource.
pub type IsCommonBinding {
  IsCommonBinding(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// The maximum allowable value set, for use when the binding strength is 'extensible' or 'preferred'. This value set is the value set from which additional codes can be taken from. This defines a 'required' binding over the top of the extensible binding.
pub type MaxValueSet {
  MaxValueSet(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
    value_uri: Option(String),
  )
}

/// The minimum allowable value set, for use when the binding strength is 'required' or 'extensible'. This value set is the minimum value set that any conformant system SHALL support.
pub type MinValueSet {
  MinValueSet(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
    value_uri: Option(String),
  )
}

/// Use this extension to indicate tha the element has an XML namespace different to http://hl7.org/fhir.
pub type Namespace {
  Namespace(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// The specific element to use in the referenced profile. This is used when a backbone element is being profiled, rather than an established type.
pub type ProfileElement {
  ProfileElement(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The default/suggested phrasing to use when prompting a human to capture the data element in question form (e.g. In a survey).
pub type Question {
  Question(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A FHIRPath statement that defines whether an element is in the slice.
pub type Selector {
  Selector(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Whether translations might be expected for this element in resource instances.
pub type Translatable {
  Translatable(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// This encounter occurs within the scope of the referenced encounter.
pub type AssociatedEncounter {
  AssociatedEncounter(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Identifies whether a patient arrives at the reporting facility via ambulance and the type of ambulance that was used.
pub type ModeOfArrival {
  ModeOfArrival(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_coding: Option(Coding),
  )
}

/// If the encountered was cancelled after it was planned, why? Applies only if the status is cancelled.
pub type ReasonCancelled {
  ReasonCancelled(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Additional instructions for the user to guide their input (i.e. a human readable version of a regular expression like "nnn-nnn-nnn"). In most UIs this is the placeholder (or 'ghost') text placed directly inside the edit controls and that disappear when the control gets the focus.
pub type EntryFormat {
  EntryFormat(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A plan, proposal or order that is fulfilled in whole or in part by this event.
pub type BasedOn {
  BasedOn(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Links to *Provenance* records for past versions of this resource that document  key state transitions or updates that are deemed “relevant” or important to a user looking at the current version of the resource. E.g, when an observation was verified or corrected.  This extension does not point to the Provenance associated with the current version of the resource - as it would be created after this version existed. The *Provenance* for the current version can be retrieved with a [` _revinclude`](search.html#revinclude).
pub type EventHistory {
  EventHistory(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// A larger event of which this particular event is a component or step.
pub type PartOf {
  PartOf(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Distinguishes the type of involvement of the performer in the event. For example, 'author',  'verifier' or 'responsible party'.
pub type PerformerFunction {
  PerformerFunction(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Captures the reason for the current state of the resource.
pub type StatusReason {
  StatusReason(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Document Structure (For testing section templates)
pub type DocumentStructure {
  DocumentStructure(section: List(BackboneElement))
}

/// Document Section Library (For testing section templates)
pub type DocumentSectionLibrary {
  DocumentSectionLibrary(section: List(Dynamic))
}

/// Identifies a parent of the relative.
pub type Parent {
  Parent(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Identifies a sibling of the relative.
pub type Sibling {
  Sibling(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// The approximate date, age, or flag indicating that the condition of the family member resolved. The abatement should only be specified if the condition is stated in the positive sense, i.e., the didNotHave flag is false.
pub type Abatement {
  Abatement(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_age: Option(Age),
    value_boolean: Option(Bool),
    value_date: Option(String),
  )
}

/// Adds additional information to a family member history supporting both the capture of mother/father relationships as well as additional observations necessary to enable genetics-based risk analysis for patients
pub type FamilyMemberHistoryForGeneticsAnalysis {
  FamilyMemberHistoryForGeneticsAnalysis(
    age_age: Option(Age),
    age_range: Option(Range),
    age_string: Option(String),
    born_date: Option(String),
    born_period: Option(Period),
    born_string: Option(String),
    condition: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    date: Option(String),
    deceased_age: Option(Age),
    deceased_boolean: Option(Bool),
    deceased_date: Option(String),
    deceased_range: Option(Range),
    deceased_string: Option(String),
    estimated_age: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    note: List(Annotation),
    patient: Option(Reference),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    relationship: Option(CodeableConcept),
    sex: Option(CodeableConcept),
    status: Option(String),
    text: Option(Narrative),
  )
}

/// A link to one to more patient records for the relation.
pub type PatientRecord {
  PatientRecord(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// A qualification of the seriousness or impact on health of the family member condition.
pub type Severity {
  Severity(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Purpose of the family member history or why it was created, such as when family member history is targeted for cardiovascular health, mental health, or genetic counseling.
pub type Type {
  Type(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Points to the Observation, AllergyIntolerance or other record that provides additional supporting information about this flag.
pub type Detail {
  Detail(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// A code that identifies the priority of the alert, for example the Alert Priority flags column in IHE PCD TF 2 Table B.8-4.
pub type Priority {
  Priority(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The absolute geographic location of the Location, expressed using the WGS84 datum (This is the same co-ordinate system used in KML).
pub type Geolocation {
  Geolocation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Information about the acceptance and relative priority assigned to the goal by the patient, practitioners and other stake-holders.
pub type Acceptance {
  Acceptance(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// The reason the goal was not accepted. Applies only if the status of the goal is rejected.
pub type ReasonRejected {
  ReasonRejected(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Establishes a relationship between this goal and other goals.
pub type Relationship {
  Relationship(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Enforces a descriptive group that can be used in definitional resources
pub type GroupDefinition {
  GroupDefinition(
    active: Option(Bool),
    actual: Option(Bool),
    characteristic: List(BackboneElement),
    code: Option(CodeableConcept),
    contained: List(Resource),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    language: Option(String),
    managing_entity: Option(Reference),
    member: Option(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    quantity: Option(Int),
    text: Option(Narrative),
    type_: Option(String),
  )
}

/// FHIR Head Circumference Profile
pub type ObservationHeadcircum {
  ObservationHeadcircum(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value: Option(Quantity),
  )
}

/// FHIR Heart Rate Profile
pub type ObservationHeartrate {
  ObservationHeartrate(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value: Option(Quantity),
  )
}

/// Allele Database.
pub type AlleleDatabase {
  AlleleDatabase(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// glstring.
pub type Glstring {
  Glstring(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// haploid.
pub type Haploid {
  Haploid(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// The platform, methodology and software applied at the time of thegenotyping.
pub type Method {
  Method(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Describes how the HLA genotyping results
pub type ProfileForHLAGenotypingResults {
  ProfileForHLAGenotypingResults(
    based_on: List(Reference),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    conclusion: Option(String),
    conclusion_code: List(CodeableConcept),
    contained: List(Resource),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: Option(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    imaging_study: List(Reference),
    implicit_rules: Option(String),
    issued: Option(String),
    language: Option(String),
    media: List(BackboneElement),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    performer: List(Reference),
    presented_form: List(Attachment),
    result: List(Reference),
    results_interpreter: List(Reference),
    specimen: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
  )
}

/// In a transaction, every single interaction can have multiple HTTP response headers returned as a result of the interaction.
pub type HttpResponseHeader {
  HttpResponseHeader(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A code that represents the preferred display order of the components of this human name.
pub type AssemblyOrder {
  AssemblyOrder(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// The portion of the family name that is derived from the person's father.
pub type FathersFamily {
  FathersFamily(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The portion of the family name that is derived from the person's mother.
pub type MothersFamily {
  MothersFamily(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The portion of the family name that is derived from the person's own surname, as distinguished from any portion that is derived from the surname of the person's partner or spouse.
pub type OwnName {
  OwnName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The prefix portion (e.g. voorvoegsel) of the family name that is derived from the person's own surname, as distinguished from any portion that is derived from the surname of the person's partner or spouse.
pub type OwnPrefix {
  OwnPrefix(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The portion of the family name that is derived from the person's partner's surname, as distinguished from any portion that is derived from the surname of the person's own name.
pub type PartnerName {
  PartnerName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The prefix portion (e.g. voorvoegsel) of the family name that is derived from the person's partner's surname, as distinguished from any portion that is derived from the surname of the person's own.
pub type PartnerPrefix {
  PartnerPrefix(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Indicates a date on which this identifier value was deemed to apply to this instance.
pub type ValidDate {
  ValidDate(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date_time: Option(String),
  )
}

/// Uses of Addresses - codes not defined as part of Address.use.
pub type ADUse {
  ADUse(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// This can be a unit designator, such as apartment number, suite number, or floor. There may be several unit designators in an address (e.g., "3rd floor, Appt. 342"). This can also be a designator pointing away from the location, rather than specifying a smaller location within some larger one (e.g., Dutch "t.o." means "opposite to" for house boats located across the street facing houses).
pub type ADXPAdditionalLocator {
  ADXPAdditionalLocator(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Any alphabetic character, fraction or other text that may appear after the numeric portion of a building number.
pub type ADXPBuildingNumberSuffix {
  ADXPBuildingNumberSuffix(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The name of the party who will take receipt at the specified address, and will take on responsibility for ensuring delivery to the target recipient.
pub type ADXPCareOf {
  ADXPCareOf(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A geographic sub-unit delineated for demographic purposes.
pub type ADXPCensusTract {
  ADXPCensusTract(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Delimiters are printed without framing white space. If no value component is provided, the delimiter appears as a line break.
pub type ADXPDelimiter {
  ADXPDelimiter(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A delivery address line is frequently used instead of breaking out delivery mode, delivery installation, etc. An address generally has only a delivery address line or a street address line, but not both.
pub type ADXPDeliveryAddressLine {
  ADXPDeliveryAddressLine(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The location of the delivery installation, usually a town or city, and is only required if the area is different from the municipality. Area to which mail delivery service is provided from any postal facility or service such as an individual letter carrier, rural route, or postal route.
pub type ADXPDeliveryInstallationArea {
  ADXPDeliveryInstallationArea(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A number, letter or name identifying a delivery installation. For example, for Station A, the delivery installation qualifier would be 'A'.
pub type ADXPDeliveryInstallationQualifier {
  ADXPDeliveryInstallationQualifier(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Indicates the type of delivery installation (the facility to which the mail will be delivered prior to final shipping via the delivery mode.) Example: post office, letter carrier depot, community mail center, station, etc.
pub type ADXPDeliveryInstallationType {
  ADXPDeliveryInstallationType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Indicates the type of service offered, method of delivery. For example: post office box, rural route, general delivery, etc.
pub type ADXPDeliveryMode {
  ADXPDeliveryMode(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Represents the routing information such as a letter carrier route number. It is the identifying number of the designator (the box number or rural route number).
pub type ADXPDeliveryModeIdentifier {
  ADXPDeliveryModeIdentifier(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Direction (e.g., N, S, W, E).
pub type ADXPDirection {
  ADXPDirection(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The number of a building, house or lot alongside the street. Also known as "primary street number". This does not number the street but rather the building.
pub type ADXPHouseNumber {
  ADXPHouseNumber(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The numeric portion of a building number.
pub type ADXPHouseNumberNumeric {
  ADXPHouseNumberNumeric(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A numbered box located in a post station.
pub type ADXPPostBox {
  ADXPPostBox(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A subsection of a municipality.
pub type ADXPPrecinct {
  ADXPPrecinct(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A street address line is frequently used instead of breaking out building number, street name, street type, etc. An address generally has only a delivery address line or a street address line, but not both.
pub type ADXPStreetAddressLine {
  ADXPStreetAddressLine(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// streetName.
pub type ADXPStreetName {
  ADXPStreetName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The base name of a roadway or artery recognized by a municipality (excluding street type and direction).
pub type ADXPStreetNameBase {
  ADXPStreetNameBase(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The designation given to the street. (e.g. Street, Avenue, Crescent, etc.).
pub type ADXPStreetNameType {
  ADXPStreetNameType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The number or name of a specific unit contained within a building or complex, as assigned by that building or complex.
pub type ADXPUnitID {
  ADXPUnitID(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Indicates the type of specific unit contained within a building or complex. E.g. Appartment, Floor.
pub type ADXPUnitType {
  ADXPUnitType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A set of codes each of which specifies a certain subcategory of the name part in addition to the main name part type.
pub type ENQualifier {
  ENQualifier(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Name Representation.
pub type ENRepresentation {
  ENRepresentation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// A set of codes advising a system or user which name in a set of names to select for a given purpose.
pub type ENUse {
  ENUse(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// An alternative representation of the same physical quantity expressed in a different unit from a different unit code system and possibly with a different value.
pub type PQTranslation {
  PQTranslation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_quantity: Option(Quantity),
  )
}

/// Provides a coded expression for the content represented in a string.
pub type SCCoding {
  SCCoding(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_coding: Option(Coding),
  )
}

/// A V3 compliant, RFC 3966 conformant URI version of the telephone or fax number.
pub type TELAddress {
  TELAddress(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_url: Option(String),
  )
}

/// If the value is not a proper value, indicates the reason.
pub type NullFlavor {
  NullFlavor(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Flag denoting whether parent item is preferred - e.g., a preferred address or telephone number.
pub type Preferred {
  Preferred(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// The primary measure of variance/uncertainty of the value (the square root of the sum of the squares of the differences between all data points and the mean).
pub type Uncertainty {
  Uncertainty(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_decimal: Option(Float),
  )
}

/// A code specifying the type of probability distribution for the uncertainty.
pub type UncertaintyType {
  UncertaintyType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// The Human Language of the item.
pub type HumanLanguage {
  HumanLanguage(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Reference to the List that a "change" list is asserting changes with respect to.
pub type ChangeBase {
  ChangeBase(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// A boundary shape that represents the outside edge of the location (in GeoJSON format) This shape may have holes, and disconnected shapes.
pub type BoundaryGeojson {
  BoundaryGeojson(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_attachment: Option(Attachment),
  )
}

/// A calculated distance between the resource and a provided location.
pub type LocationDistance {
  LocationDistance(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_distance: Option(Distance),
  )
}

/// Assessment of resource match outcome - how likely this resource is to be a match.
pub type MatchGrade {
  MatchGrade(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Identifies the maximum number of decimal places that may be specified for the data element.
pub type MaxDecimalPlaces {
  MaxDecimalPlaces(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// For attachment answers, indicates the maximum size an attachment can be.
pub type MaxSize {
  MaxSize(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_decimal: Option(Float),
  )
}

/// The inclusive upper bound on the range of allowed values for the data element.
pub type MaxValue {
  MaxValue(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_time: Option(String),
  )
}

/// This extension enables the capability currently available through MSH-16 (Application Level acknowledgement) in HL7 Version 2 to declare at a message instance level whether a response is required or only upon error or success, or never.
pub type MessageheaderResponseRequest {
  MessageheaderResponseRequest(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Identifies the kind(s) of attachment allowed to be sent for an element.
pub type MimeType {
  MimeType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// The minimum number of characters that must be present in the simple data type to be considered a "valid" instance.
pub type MinLength {
  MinLength(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// The inclusive lower bound on the range of allowed values for the data element.
pub type MinValue {
  MinValue(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_integer: Option(Int),
    value_time: Option(String),
  )
}

/// A human language representation of the concept (resource/element), as a url that is a reference to a portion of the narrative of a resource ([DomainResource.text](narrative.html)).
pub type NarrativeLink {
  NarrativeLink(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_url: Option(String),
  )
}

/// Materials used or needed to feed the patient.
pub type AdaptiveFeedingDevice {
  AdaptiveFeedingDevice(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The position of the body when the observation was done, e.g. standing, sitting. To be used only when the body position in not precoordinated in the observation code.
pub type BodyPosition {
  BodyPosition(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The qualitative change in the value relative to the previous measurement. Usually only recorded if the change is clinically significant.
pub type Delta {
  Delta(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// A code representing the the type of device used for this observation.  Should only be used if not implicit in the code found in `Observation.code`.
pub type DeviceCode {
  DeviceCode(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// A code representing the  focus of an observation when the focus is not the patient of record.  In other words, the focus of the observation is different from `Observation.subject`.   An example use case would be using the *Observation* resource to capture whether the mother is trained to change her child's tracheostomy tube.  In this example, the child is the patient of record and the mother is focal subject referenced using this extension.  Other example focal subjects include spouses, related persons, feti, or  donors.
pub type FocusCode {
  FocusCode(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The Provenance/AuditEvent resources can represent the same information.  Note that the Provenance/AuditEvent resources can represent the same information.
pub type GatewayDevice {
  GatewayDevice(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Describes how the observation resource is used to report structured genetic test results
pub type ObservationGenetics {
  ObservationGenetics(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_instant: Option(String),
    effective_period: Option(Period),
    effective_timing: Option(Timing),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value_boolean: Option(Bool),
    value_codeable_concept: Option(CodeableConcept),
    value_date_time: Option(String),
    value_integer: Option(Int),
    value_period: Option(Period),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_sampled_data: Option(SampledData),
    value_string: Option(String),
    value_time: Option(String),
  )
}

/// Allele information.
pub type Allele {
  Allele(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// AminoAcidChange information.
pub type AminoAcidChange {
  AminoAcidChange(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Ancestry information.
pub type Ancestry {
  Ancestry(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// A variation that increases or decreases the copy number of a given region ([SO:0001019](http://www.sequenceontology.org/browser/current_svn/term/SO:0001019)). Values: amplification/deletion/LOH.
pub type CopyNumberEvent {
  CopyNumberEvent(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// A human readable name for the region of interest. Typically Exon #, Intron # or other. NOTE: This is not standardized and is mainly for convenience and display purposes.  LOINC Code: ([47999-8](http://loinc.org/47999-8)).
pub type DNARegionName {
  DNARegionName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A region (or regions) that includes all of the sequence elements necessary to encode a functional transcript. A gene may include regulatory regions, transcribed regions and/or other functional sequence regions ([SO:0000704](http://www.sequenceontology.org/browser/current_svn/term/SO:0000704)). This element is the official gene symbol approved by the HGNC, which is a short abbreviated form of the gene name ([HGNC](http://www.genenames.org)). LOINC Code: ([48018-6](http://loinc.org/48018-6)).
pub type Gene {
  Gene(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Source of sample used to determine the sequence in sequencing lab -- germline, somatic, prenatal. LOINC Code: ([48002-0](http://loinc.org/48002-0)).
pub type GenomicSourceClass {
  GenomicSourceClass(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Clinical Interpretations for variant. It's a reference to an Observation resource.
pub type Interpretation {
  Interpretation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Phase set information.
pub type PhaseSet {
  PhaseSet(
    extension: List(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Variant information.
pub type Variant {
  Variant(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Other preceding or concurrent observations that must be known to correctly interpret the the observation.  For example an fiO2 measure taken alongside of a SpO2 measurement.  See the [Observation notes](observation.html#notes) section for additional guidance.
pub type Precondition {
  Precondition(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Reference to reagents used to generate this observation.  This is intended for this for in-lab transactions between instruments and Laboratory Information Systems (LIS).
pub type Reagent {
  Reagent(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Secondary findings are genetic test results that provide information about variants in a gene unrelated to the primary purpose for the testing, most often discovered when [Whole Exome Sequencing (WES)](https://en.wikipedia.org/wiki/Exome_sequencing) or [Whole Genome Sequencing (WGS)](https://en.wikipedia.org/wiki/Whole_genome_sequencing) is performed. This extension should be used to denote when a genetic finding is being shared as a secondary finding, and ideally refer to a corresponding guideline or policy statement.
/// 
/// For more detail, please see:
pub type SecondaryFinding {
  SecondaryFinding(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// This observation follows the target observation (e.g. timed tests such as Glucose Tolerance Test).
pub type SequelTo {
  SequelTo(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// A code representing the the type of specimen used for this observation.  Should only be used if not implicit in the code found in `Observation.code`.
pub type SpecimenCode {
  SpecimenCode(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// A specific offset time in milliseconds from the stated time in the Observation.appliesDateTime to allow for representation of sequential recording  of sampled data from the same lead or data stream.  For example, an ECG recorder may record sequentially 3 leads four time to receive 12-lead ECG, see [ISO 22077](https://www.iso.org/obp/ui/#iso:std:61871:en).
pub type TimeOffset {
  TimeOffset(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// Link to an actual medication administration record with the full details of the administration, if a link is known.
pub type Administration {
  Administration(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Additional details about the clinical management provided for this Reaction Event.
pub type Careplan {
  Careplan(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Record of the date and/or time of the first exposure to the Substance for this Reaction Event.
pub type ExposureDate {
  ExposureDate(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date_time: Option(String),
  )
}

/// Text description about exposure to the Substance.
pub type ExposureDescription {
  ExposureDescription(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The amount of time the individual was exposed to the Substance.
pub type ExposureDuration {
  ExposureDuration(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_duration: Option(Duration),
  )
}

/// Text description about the clinical management provided.
pub type Management {
  Management(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Observations that confirm or refute the risk and/or the substance.
pub type Test {
  Test(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// When the base type is an abstract type (e.g. Resource or Element) then this extension defines which concrete types are allowed to be used for a parameter. In the absence of this extension, any type is allowed.
pub type AllowedType {
  AllowedType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Identifies a profile structure or implementation Guide that applies to the datatype this element refers to. If any profiles are specified, then the content must conform to at least one of them. The URL can be a local reference - to a contained StructureDefinition, or a reference to another StructureDefinition or Implementation Guide by a canonical URL. When an implementation guide is specified, the type SHALL conform to at least one profile defined in the implementation guide.
pub type Profile {
  Profile(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// A reference to where the rule is defined (based on the authoritative URLs in the applicable conformance resources).
pub type Authority {
  Authority(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Helps a user track down the source of the problem.
pub type IssueSource {
  IssueSource(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A numeric value that allows the comparison (less than, greater than) or other numerical 
/// manipulation of a concept (e.g. Adding up components of a score). Scores are usually a whole number, but occasionally decimals are encountered in scores.
pub type OrdinalValue {
  OrdinalValue(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_decimal: Option(Float),
  )
}

/// This Contact is the preferred contact at this organization for the purpose of the contact
/// 
/// There can be multiple contacts on an Organizations record with this value set to true, but these should all have different purpose values.
pub type PreferredContact {
  PreferredContact(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Flag indicating if the specialty is the primary specialty of the provider. Normally, a practitioner will have one primary specialty, but in some cases more than one can be primary.
pub type PrimaryInd {
  PrimaryInd(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// A human language representation of the concept (resource/element) as seen/selected/uttered by the user who entered the data and/or which represents the full intended meaning of the user. This can be provided either directly as text, or as a url that is a reference to a portion of the narrative of a resource ([DomainResource.text](narrative.html)).
pub type OriginalText {
  OriginalText(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// FHIR Oxygen Saturation Profile
pub type ObservationOxygensat {
  ObservationOxygensat(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value: Option(Quantity),
  )
}

/// This specifies the fullUrl for the resource in parameters.resource, if there is one. When fullUrl is provided, ithe [resource resolution method described for Bundle](bundle.html#references).
pub type FullUrl {
  FullUrl(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Code indication the adoption status of the patient.
pub type AdoptionInfo {
  AdoptionInfo(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// This patient is known to be an animal.
pub type Animal {
  Animal(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// The registered place of birth of the patient. A sytem may use the address.text if they don't store the birthPlace address in discrete elements.
pub type BirthPlace {
  BirthPlace(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
  )
}

/// The time of day that the Patient was born. This includes the date to ensure that the timezone information can be communicated effectively.
pub type BirthTime {
  BirthTime(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date_time: Option(String),
  )
}

/// Flag indicating whether the patient authorized the donation of body parts after death.
pub type CadavericDonor {
  CadavericDonor(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// The patient's legal status as citizen of a country.
pub type Citizenship {
  Citizenship(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// A group or place of religious practice that may provide services to the patient.
pub type Congregation {
  Congregation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Value(s) identifying physical or mental condition(s) that limits a person's movements, senses, or activities.
pub type Disability {
  Disability(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The gender the patient identifies with. The Patient's gender identity is used as guidance (e.g. for staff) about how to interact with the patient.
pub type GenderIdentity {
  GenderIdentity(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The importance of the patient (e.g. VIP).
pub type Importance {
  Importance(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// This Patient requires an interpreter to communicate healthcare information to the practitioner.
pub type InterpreterRequired {
  InterpreterRequired(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Mother's maiden (unmarried) name, commonly collected to help verify patient identity.
pub type MothersMaidenName {
  MothersMaidenName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The nationality of the patient.
pub type Nationality {
  Nationality(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Indicates what mode of communication the patient prefers to use for the indicated language.
pub type PreferenceType {
  PreferenceType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_coding: Option(Coding),
  )
}

/// Proficiency level of the communication.
pub type Proficiency {
  Proficiency(
    extension: List(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// The patient's professed religious affiliations.
pub type Religion {
  Religion(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Explanation of what this profile contains/is for.
pub type PICOElementProfile {
  PICOElementProfile(
    approval_date: Option(String),
    author: List(ContactDetail),
    characteristic: List(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    note: List(Annotation),
    publisher: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    short_title: Option(String),
    status: Option(String),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// This extension should be used to specifiy that a practioner or RelatedPerson resource is a service animal.
pub type AnimalSpecies {
  AnimalSpecies(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The approach body site used for this procedure.  Multiple locations are allowed.
pub type ApproachBodyStructure {
  ApproachBodyStructure(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// This procedure is because of the related item.
pub type CausedBy {
  CausedBy(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// The target of the extension is a distinct actor from the requester and has decision-making authority over the service and takes direct responsibility to manage the service.
pub type DirectedBy {
  DirectedBy(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
    value_reference: Option(Reference),
  )
}

/// The time of the first incision.
pub type IncisionDateTime {
  IncisionDateTime(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date_time: Option(String),
  )
}

/// A code to track a detailed progress of  a procedure (e.g. In Recovery, Prepared for Surgery).
pub type ProgressStatus {
  ProgressStatus(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The target body site used for this procedure.  Multiple locations are allowed.
pub type TargetBodyStructure {
  TargetBodyStructure(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Guidance on using Provenance for related history elements
pub type ProvenanceRelevantHistory {
  ProvenanceRelevantHistory(
    activity: Option(CodeableConcept),
    agent: Option(BackboneElement),
    contained: List(Resource),
    entity: List(BackboneElement),
    extension: List(Extension),
    id: Option(Dynamic),
    implicit_rules: Option(String),
    language: Option(String),
    location: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    occurred_date_time: Option(String),
    policy: List(String),
    reason: List(CodeableConcept),
    recorded: Option(String),
    signature: List(Signature),
    target: List(Reference),
    text: Option(Narrative),
  )
}

/// Explicit precision of the number. This is the number of significant decimal places after the decimal point, irrespective of how many are actually present in the explicitly represented decimal.
pub type Precision {
  Precision(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// This identifies the underlying type in a profile, when a questionnaire is generated from a profile.
pub type BaseType {
  BaseType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Identifies the desired orientation when rendering a list of choices (typically radio-box or check-box lists).
pub type ChoiceOrientation {
  ChoiceOrientation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// An invariant that must be satisfied before responses to the questionnaire can be considered "complete".
pub type Constraint {
  Constraint(
    extension: List(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Describes the intended purpose of the rendered text.  For example - instructions, guidance on access control, maintenance information, etc.
pub type DisplayCategory {
  DisplayCategory(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// For questionnaires generated from FHIR profiles, indicates the FHIR data type or resource type that corresponds to this node.
pub type FhirType {
  FhirType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// If true, indicates that the extended item should not be displayed to the user.
pub type Hidden {
  Hidden(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// The type of data entry control or structure that should be used to render the item.
pub type ItemControl {
  ItemControl(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The maximum number of times the group must appear, or the maximum number of answers for a question - when greater than 1 and not unlimited.
pub type MaxOccurs {
  MaxOccurs(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// The minimum number of times the group must appear, or the minimum number of answers for a question - when greater than 1.
pub type MinOccurs {
  MinOccurs(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// If true, indicates that if this answerOption is selected, no other possible answers may be selected, even if the item is a repeating question.
pub type OptionExclusive {
  OptionExclusive(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// The label to list in front of a code when presenting a list of possible values in a questionnaire-like fashion.
pub type OptionPrefix {
  OptionPrefix(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Identifies a filter to apply when looking up candidate answers for the question.
pub type ReferenceFilter {
  ReferenceFilter(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Where the type for a question is "Reference", indicates a profile that the resource instances pointed to in answers to this question must be valid against.
pub type ReferenceProfile {
  ReferenceProfile(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
  )
}

/// Where the type for a question is "Reference", indicates a type of resource that is permitted.
pub type ReferenceResource {
  ReferenceResource(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Indicates that a signature (of the specified type) is needed when completing the QuestionnaireResponse.
pub type SignatureRequired {
  SignatureRequired(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// For slider-based controls, indicates the step size to use when toggling the control up or down.
pub type SliderStepValue {
  SliderStepValue(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// A URL that resolves to additional supporting information or guidance related to the question.
pub type SupportLink {
  SupportLink(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Provides a computable unit of measure associated with numeric questions to support subsequent computation on responses. This is for use on items of type integer and decimal, and it's purpose is to support converting the integer or decimal answer into a Quantity when extracting the data into a resource.
pub type Unit {
  Unit(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_coding: Option(Coding),
  )
}

/// A unit that the user may choose when providing a quantity value.
pub type UnitOption {
  UnitOption(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_coding: Option(Coding),
  )
}

/// A set of units that the user may choose when providing a quantity value.
pub type UnitValueSet {
  UnitValueSet(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
  )
}

/// Identifies that the specified element should only appear in certain "modes" of operation.
pub type UsageMode {
  UsageMode(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Indicates how the individual completing the QuestionnaireResponse provided their responses.
pub type CompletionMode {
  CompletionMode(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// The factor(s) that caused the questionnaire to be answered.
pub type Reason {
  Reason(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Individual responsible for ensuring that the questionnaire response have been completed appropriately and signs off on the content.
pub type Reviewer {
  Reviewer(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// A regular expression that defines the syntax for the data element to be considered valid.
pub type Regex {
  Regex(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Specifies that a date is relative to some event. The event happens [Duration] after [Event].
pub type RelativeDateCriteria {
  RelativeDateCriteria(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Provides a rendered version of the value intended for human display.  For example, a sensitive identifier (e.g. social security number) partially obscured by asterisks; a drivers licence number with dashes inserted; a date formatted as MMM dd, yyyy; etc.
pub type RenderedValue {
  RenderedValue(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// This is an equivalent of the string on which the extension is sent, but includes additional markdown (see documentation about [markdown](datatypes.html#markdown). Note that using HTML  [xhtml](extension-rendering-xhtml.html) can allow for greater precision of display.
pub type Markdown {
  Markdown(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_markdown: Option(String),
  )
}

/// Identifies how the specified element should be rendered when displayed.
pub type Style {
  Style(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Indicates that the style extensions (style, markdown and xhtml) in this resource instance are essential to the interpretation of the instance and that systems that are not capable of rendering using those extensions should not be used to render the resource.
pub type StyleSensitive {
  StyleSensitive(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// This is an equivalent of the string on which the extension is sent, but includes additional XHTML markup, such as bold, italics, styles, tables, etc. Existing [restrictions on XHTML content](narrative.html#security) apply. Note that using [markdown](extension-rendering-markdown.html) allows for greater flexibility of display.
pub type Xhtml {
  Xhtml(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// If true indicates that the request is asking for the specified action to not occur.
pub type DoNotPerform {
  DoNotPerform(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Insurance plans, coverage extensions, pre-authorizations and/or pre-determinations that may be relevant in delivering the requested service.
pub type Insurance {
  Insurance(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Identifies the relative preference of alternative performers when the request lists multiple performers.
pub type PerformerOrder {
  PerformerOrder(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// Links to Provenance records for past versions of this resource or fulfilling request or event resources that identify key state transitions or updates that are likely to be relevant to a user looking at the current version of the resource.
pub type RelevantHistory {
  RelevantHistory(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// The date on which the asset content was approved by the publisher. Approval happens once when the content is officially approved for usage.
pub type ApprovalDate {
  ApprovalDate(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date: Option(String),
  )
}

/// The period during which the resource content was or is planned to be effective.
pub type EffectivePeriod {
  EffectivePeriod(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_period: Option(Period),
  )
}

/// The date on which the asset content was last reviewed. Review happens periodically after that, but doesn't change the original approval date.
pub type LastReviewDate {
  LastReviewDate(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date: Option(String),
  )
}

/// Indicates that the resource is related to either the measurement, achievement or progress towards the referenced goal.  For example, a Procedure to exercise pertainsToGoal of losing weight.
pub type PertainsToGoal {
  PertainsToGoal(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// FHIR Respiratory Rate Profile
pub type ObservationResprate {
  ObservationResprate(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value: Option(Quantity),
  )
}

/// Describes how the ServiceRequest resource is used to for genetics
pub type ServiceRequestGenetics {
  ServiceRequestGenetics(
    as_needed_boolean: Option(Bool),
    as_needed_codeable_concept: Option(CodeableConcept),
    authored_on: Option(String),
    based_on: List(Reference),
    body_site: List(CodeableConcept),
    category: List(CodeableConcept),
    code: Option(CodeableConcept),
    contained: List(Resource),
    do_not_perform: Option(Bool),
    encounter: Option(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    instantiates_canonical: List(String),
    instantiates_uri: List(String),
    insurance: List(Reference),
    intent: Option(String),
    language: Option(String),
    location_code: List(CodeableConcept),
    location_reference: List(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    note: List(Annotation),
    occurrence_date_time: Option(String),
    occurrence_period: Option(Period),
    occurrence_timing: Option(Timing),
    order_detail: List(CodeableConcept),
    patient_instruction: Option(String),
    performer: List(Reference),
    performer_type: Option(CodeableConcept),
    priority: Option(String),
    quantity_quantity: Option(Quantity),
    quantity_range: Option(Range),
    quantity_ratio: Option(Ratio),
    reason_code: List(CodeableConcept),
    reason_reference: List(Reference),
    relevant_history: List(Reference),
    replaces: List(Reference),
    requester: Option(Reference),
    requisition: Option(Identifier),
    specimen: List(Reference),
    status: Option(String),
    subject: Option(Reference),
    supporting_info: List(Reference),
    text: Option(Narrative),
  )
}

/// The specific diagnostic investigations that are requested as part of this request. Sometimes, there can only be one item per request, but in most contexts, more than one investigation can be requested.
pub type Item {
  Item(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Reference to a specific Questionnaire Resource as an ordered item.  Allows for ordering a specific questionnaire to be completed.
pub type QuestionnaireRequest {
  QuestionnaireRequest(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Enforces the minimum information set for the activity definition metadata required by HL7 and other organizations that share and publish activity definitions
pub type ShareableActivityDefinition {
  ShareableActivityDefinition(
    approval_date: Option(String),
    author: List(ContactDetail),
    body_site: List(CodeableConcept),
    code: Option(CodeableConcept),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    do_not_perform: Option(Bool),
    dosage: List(Dosage),
    dynamic_value: List(BackboneElement),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    intent: Option(String),
    jurisdiction: List(CodeableConcept),
    kind: Option(String),
    language: Option(String),
    last_review_date: Option(String),
    library: List(String),
    location: Option(Reference),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    observation_requirement: List(Reference),
    observation_result_requirement: List(Reference),
    participant: List(BackboneElement),
    priority: Option(String),
    product_codeable_concept: Option(CodeableConcept),
    product_reference: Option(Reference),
    profile: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    quantity: Option(Quantity),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    specimen_requirement: List(Reference),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    timing_age: Option(Age),
    timing_date_time: Option(String),
    timing_duration: Option(Duration),
    timing_period: Option(Period),
    timing_range: Option(Range),
    timing_timing: Option(Timing),
    title: Option(String),
    topic: List(CodeableConcept),
    transform: Option(String),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Enforces the minimum information set for the value set metadata required by HL7 and other organizations that share and publish value sets
pub type ShareableCodeSystem {
  ShareableCodeSystem(
    case_sensitive: Option(Bool),
    compositional: Option(Bool),
    concept: List(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    content: Option(String),
    copyright: Option(String),
    count: Option(Int),
    date: Option(String),
    description: Option(String),
    experimental: Option(Bool),
    extension: List(Extension),
    filter: List(BackboneElement),
    hierarchy_meaning: Option(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    property: List(BackboneElement),
    publisher: Option(String),
    purpose: Option(String),
    status: Option(String),
    supplements: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    value_set: Option(String),
    version: Option(String),
    version_needed: Option(Bool),
  )
}

/// Enforces the minimum information set for the library metadata required by HL7 and other organizations that share and publish libraries
pub type ShareableLibrary {
  ShareableLibrary(
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    content: List(Attachment),
    copyright: Option(String),
    data_requirement: List(DataRequirement),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    parameter: List(ParameterDefinition),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Enforces the minimum information set for the measure metadata required by HL7 and other organizations that share and publish measures
pub type ShareableMeasure {
  ShareableMeasure(
    approval_date: Option(String),
    author: List(ContactDetail),
    clinical_recommendation_statement: Option(String),
    composite_scoring: Option(CodeableConcept),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    definition: List(String),
    description: Option(String),
    disclaimer: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    group: List(BackboneElement),
    guidance: Option(String),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    improvement_notation: Option(CodeableConcept),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    library: List(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    rate_aggregation: Option(String),
    rationale: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    risk_adjustment: Option(String),
    scoring: Option(CodeableConcept),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    supplemental_data: List(BackboneElement),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: List(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Enforces the minimum information set for the plan definition metadata required by HL7 and other organizations that share and publish plan definitions
pub type ShareablePlanDefinition {
  ShareablePlanDefinition(
    action: List(BackboneElement),
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    experimental: Option(Bool),
    extension: List(Extension),
    goal: List(BackboneElement),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    library: List(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    status: Option(String),
    subject_codeable_concept: Option(CodeableConcept),
    subject_reference: Option(Reference),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    type_: Option(CodeableConcept),
    url: Option(String),
    usage: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Enforces the minimum information set for the value set metadata required by HL7 and other organizations that share and publish value sets
pub type ShareableValueSet {
  ShareableValueSet(
    compose: Option(BackboneElement),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    expansion: Option(BackboneElement),
    experimental: Option(Bool),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    immutable: Option(Bool),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    publisher: Option(String),
    purpose: Option(String),
    status: Option(String),
    text: Option(Narrative),
    title: Option(String),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// The urgency of sample collection, such as STAT, ASAP, ASAP-ED, ROUTINE, ROUTINE-AM, etc….
pub type CollectionPriority {
  CollectionPriority(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// If the recorded quantity of the specimen is reported as a weight, if it is a dry weight.
pub type IsDryWeight {
  IsDryWeight(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Period or duration of processing.
pub type ProcessingTime {
  ProcessingTime(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_duration: Option(Duration),
    value_period: Option(Period),
  )
}

/// An assigned number on the specimen denoting the order of collection.
pub type SequenceNumber {
  SequenceNumber(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// Special handling during the collection, transport, or storage of the specimen.
pub type SpecialHandling {
  SpecialHandling(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// A canonical reference to a StructureDefinition that this is derived from. This is a de-normalization of a chain of StructureDefinition.baseDefinition.
pub type Ancestor {
  Ancestor(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// An additional version that this profile apples to, other than the version explicitly stated in StructureDefinition.fhirVersion.
pub type ApplicableVersion {
  ApplicableVersion(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// The category under which the resource type is presented on the official resource list.
pub type Category {
  Category(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A specific instruction to use an intermediate parent class when generating code for the classes.
pub type CodegenSuper {
  CodegenSuper(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Instances can only be valid against this StructureDefinition, if they also sucessfully validate against the dependent profile identified in this extension.
pub type Dependencies {
  Dependencies(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
  )
}

/// Hinting information for the narrative generator - a series of name: value; pairs.
pub type DisplayHint {
  DisplayHint(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// A name to use for the type, in implementations. This is a suggestion; it's not a normative part of the FHIR specification, but it does appear in the UML diagrams, and is used in generated code, schemas, etc.to identify the type.
pub type ExplicitTypeName {
  ExplicitTypeName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The FMM level assigned to the artifact.
pub type Fmm {
  Fmm(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// The FMM level that would be assigned to the artifact if it had no warnings.
pub type FmmNoWarnings {
  FmmNoWarnings(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_integer: Option(Int),
  )
}

/// For circular references (references back to the same type of resource): whether they are allowed to transitively point back to the same instance (false), or whether the relationship must be a strict one-way hierarchy (true).
pub type Hierarchy {
  Hierarchy(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// The JSON type of a property - used for the value property of a primitive type (for which there is no type in the FHIR typing system).
pub type JsonType {
  JsonType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// If this StructureDefinition is normative, which was the first normative version.
pub type NormativeVersion {
  NormativeVersion(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// The XML (schema) type of a property as used in RDF - used for the value attribute of a primitive type (for which there is no type in the FHIR typing system).
pub type RdfType {
  RdfType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Provides general guidance around the kind of access Control to Read, Search, Create, Update, or Delete the resource.
pub type SecurityCategory {
  SecurityCategory(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// The Current HL7 ballot/Standards status of this artifact.
pub type StandardsStatus {
  StandardsStatus(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Additional text for the summary presentation.
pub type Summary {
  Summary(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_markdown: Option(String),
  )
}

/// A name to use to show mappings of this type in the generated summary tables.
pub type TableName {
  TableName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Status code taken from [HL7 template specification](http://www.hl7.org/implement/standards/product_brief.cfm?product_id=377) - allows for alignment with the template DSTU, and has more authoring status codes.
pub type TemplateStatus {
  TemplateStatus(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// The work group that owns and maintains this resource.
pub type Wg {
  Wg(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Whether elements can come in any order in XML.
pub type XmlNoOrder {
  XmlNoOrder(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// The XML (schema) type of a property - used for the value attribute of a primitive type (for which there is no type in the FHIR typing system).
pub type XmlType {
  XmlType(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// Explanation of what this profile contains/is for.
pub type EvidenceSynthesisProfile {
  EvidenceSynthesisProfile(
    approval_date: Option(String),
    author: List(ContactDetail),
    contact: List(ContactDetail),
    contained: List(Resource),
    copyright: Option(String),
    date: Option(String),
    description: Option(String),
    editor: List(ContactDetail),
    effective_period: Option(Period),
    endorser: List(ContactDetail),
    exposure_background: Option(Reference),
    exposure_variant: List(Reference),
    extension: List(Extension),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    jurisdiction: List(CodeableConcept),
    language: Option(String),
    last_review_date: Option(String),
    meta: Option(Meta),
    modifier_extension: List(Extension),
    name: Option(String),
    note: List(Annotation),
    outcome: List(Reference),
    publisher: Option(String),
    related_artifact: List(RelatedArtifact),
    reviewer: List(ContactDetail),
    short_title: Option(String),
    status: Option(String),
    subtitle: Option(String),
    text: Option(Narrative),
    title: Option(String),
    topic: List(CodeableConcept),
    url: Option(String),
    use_context: List(UsageContext),
    version: Option(String),
  )
}

/// Identifies the individuals who are candidates for being the owner of the task.
pub type CandidateList {
  CandidateList(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// When present, this extension indicate that the event actually only occurs on the specified days of the month, on the times as otherwise specified by the timing schedule.
pub type DayOfMonth {
  DayOfMonth(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_positive_int: Option(Int),
  )
}

/// Days of a possibly repeating cycle on which the action is to be performed. The cycle is defined by the first action with a timing element that is a parent of the daysOfCycle.
pub type DaysOfCycle {
  DaysOfCycle(
    extension: List(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// If true, indicates that the specified times, frequencies, periods are expected to be adhered to as precisely as possible.  If false, indicates that a typical degree of variability based on institutional and/or patient convenience is acceptable.
pub type Exact {
  Exact(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Language translation from base language of resource to another language.
pub type Translation {
  Translation(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// An IANA timezone code for  the timezone offset per [BCP 175](https://www.iana.org/go/rfc6557). The offset is specified as part of a dateTime/instant (or using the tzOffset extension on a date if necessary). The timezone code may also be provided to allow for human display of the location associated with the offset.
pub type TimezoneCode {
  TimezoneCode(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// Timezone offset, for dates where timezone is not allowed as part of the base date.
pub type TimezoneOffset {
  TimezoneOffset(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The date when the associated Value Set Definition Version activity status is in effect.
pub type ActivityStatusDate {
  ActivityStatusDate(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_date: Option(String),
  )
}

/// A reference to the authoritative accessible, persisted source of truth of the entire Value Set Definition, including textual information and available versions.
pub type AuthoritativeSource {
  AuthoritativeSource(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// If this a case sensitive code.
pub type CaseSensitive {
  CaseSensitive(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// A definition that describes the meaning of this code when used as part of this value set.
pub type ConceptDefinition {
  ConceptDefinition(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// if ture, indicates that the concept is deprecated from the value set - that is, it should not be used, and is planned to be withdrawn.
pub type Deprecated {
  Deprecated(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// This extension declares a group of concepts that is generated into the ValueSet.expansion.contains hierarchy when the expansion is generated for a UI. THere is no inherent assigned meaning to the hierarchy; it is used to help the user navigate the concepts. Each group has a display and/or a code, and a list of members, which are either concepts in the value set, or other groups (by code).
pub type ExpandGroup {
  ExpandGroup(
    extension: List(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_address: Option(Address),
    value_age: Option(Age),
    value_annotation: Option(Annotation),
    value_attachment: Option(Attachment),
    value_base64binary: Option(String),
    value_boolean: Option(Bool),
    value_canonical: Option(String),
    value_code: Option(String),
    value_codeable_concept: Option(CodeableConcept),
    value_coding: Option(Coding),
    value_contact_detail: Option(ContactDetail),
    value_contact_point: Option(ContactPoint),
    value_contributor: Option(Contributor),
    value_count: Option(Count),
    value_data_requirement: Option(DataRequirement),
    value_date: Option(String),
    value_date_time: Option(String),
    value_decimal: Option(Float),
    value_distance: Option(Distance),
    value_dosage: Option(Dosage),
    value_duration: Option(Duration),
    value_expression: Option(Expression),
    value_human_name: Option(HumanName),
    value_id: Option(String),
    value_identifier: Option(Identifier),
    value_instant: Option(String),
    value_integer: Option(Int),
    value_markdown: Option(String),
    value_meta: Option(Meta),
    value_money: Option(Money),
    value_oid: Option(String),
    value_parameter_definition: Option(ParameterDefinition),
    value_period: Option(Period),
    value_positive_int: Option(Int),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_reference: Option(Reference),
    value_related_artifact: Option(RelatedArtifact),
    value_sampled_data: Option(SampledData),
    value_signature: Option(Signature),
    value_string: Option(String),
    value_time: Option(String),
    value_timing: Option(Timing),
    value_trigger_definition: Option(TriggerDefinition),
    value_unsigned_int: Option(Int),
    value_uri: Option(String),
    value_url: Option(String),
    value_usage_context: Option(UsageContext),
    value_uuid: Option(String),
  )
}

/// Defines how concepts are processed into the expansion when it's for UI presentation.
pub type ExpandRules {
  ExpandRules(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// The logical URL of the ValueSet definition that was used to generate this expansion.
pub type ExpansionSource {
  ExpansionSource(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Whether this is intended to be used with an extensible binding or not.
pub type Extensible {
  Extensible(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Declares what the source of this parameter is.
pub type ParameterSource {
  ParameterSource(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_code: Option(String),
  )
}

/// An expression that provides an alternative definition of the content of the value set in some form that is not computable - e.g instructions that could only be followed by a human.
pub type RulesText {
  RulesText(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_markdown: Option(String),
  )
}

/// A special note for implementers about the status of the resource.
pub type SpecialStatus {
  SpecialStatus(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The entity that is responsible for the content of the Value Set Definition. This is a textual description of the organizational entity responsible for the content and maintenance.
pub type Steward {
  Steward(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_contact_detail: Option(ContactDetail),
  )
}

/// This extension declares that a value set depends on a particular supplement and should not be used in its absence.
pub type Supplement {
  Supplement(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
  )
}

/// Allows a direct reference to the code system for FHIR query.
pub type System {
  System(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
  )
}

/// The human-readable name for the code system.
pub type SystemName {
  SystemName(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_string: Option(String),
  )
}

/// The formal URI for the code system.  I.e. ValueSet.codeSystem.system (or its equivalent).
pub type SystemRef {
  SystemRef(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Marks that the expansion is  incomplete, because the full value set is too large to represent, and the client asked for an incomplete fragment.
pub type Toocostly {
  Toocostly(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Marks that the expansion is  incomplete, and values other than those listed may be valid. This may be used because post-coordinated codes are allowed, and no practical expansion can be produced.
pub type Unclosed {
  Unclosed(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_boolean: Option(Bool),
  )
}

/// Variable specifying a logic to generate a variable for use in subsequent logic.  The name of the variable will be added to FHIRPath's context when processing descendants of the element that contains this extension.
pub type Variable {
  Variable(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_expression: Option(Expression),
  )
}

/// FHIR Vital Signs Profile
pub type ObservationVitalsigns {
  ObservationVitalsigns(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value_boolean: Option(Bool),
    value_codeable_concept: Option(CodeableConcept),
    value_date_time: Option(String),
    value_integer: Option(Int),
    value_period: Option(Period),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_sampled_data: Option(SampledData),
    value_string: Option(String),
    value_time: Option(String),
  )
}

/// FHIR Vital Signs Panel Profile
pub type ObservationVitalspanel {
  ObservationVitalspanel(
    based_on: List(Reference),
    body_site: Option(CodeableConcept),
    category: Option(CodeableConcept),
    code: Option(CodeableConcept),
    component: List(BackboneElement),
    contained: List(Resource),
    data_absent_reason: Option(CodeableConcept),
    derived_from: List(Reference),
    device: Option(Reference),
    effective_date_time: Option(String),
    effective_period: Option(Period),
    encounter: Option(Reference),
    extension: List(Extension),
    focus: List(Reference),
    has_member: List(Reference),
    id: Option(Dynamic),
    identifier: List(Identifier),
    implicit_rules: Option(String),
    interpretation: List(CodeableConcept),
    issued: Option(String),
    language: Option(String),
    meta: Option(Meta),
    method: Option(CodeableConcept),
    modifier_extension: List(Extension),
    note: List(Annotation),
    part_of: List(Reference),
    performer: List(Reference),
    reference_range: List(BackboneElement),
    specimen: Option(Reference),
    status: Option(String),
    subject: Option(Reference),
    text: Option(Narrative),
    value_boolean: Option(Bool),
    value_codeable_concept: Option(CodeableConcept),
    value_date_time: Option(String),
    value_integer: Option(Int),
    value_period: Option(Period),
    value_quantity: Option(Quantity),
    value_range: Option(Range),
    value_ratio: Option(Ratio),
    value_sampled_data: Option(SampledData),
    value_string: Option(String),
    value_time: Option(String),
  )
}

/// The URL pointing to a FHIR-defined protocol, guideline, orderset or other definition that is adhered to in whole or in part by the event or request resource.
pub type InstantiatesCanonical {
  InstantiatesCanonical(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_canonical: Option(String),
  )
}

/// The URL pointing to an externally maintained protocol, guideline, orderset or other definition that is adhered to in whole or in part by the event or request resource.
pub type InstantiatesUri {
  InstantiatesUri(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_uri: Option(String),
  )
}

/// Describes why the event occurred in coded or textual form.
pub type ReasonCode {
  ReasonCode(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_codeable_concept: Option(CodeableConcept),
  )
}

/// Indicates another resource whose existence justifies this event.
pub type ReasonReference {
  ReasonReference(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}

/// Other resources *from the patient record* that may be relevant to the event.  The information from these resources was either used to create the instance or is provided to help with its interpretation.  This extension **should not** be used if more specific  inline elements  or extensions are available.  For example, use `Observation.hasMember`  instead of supportingInformation for  representing the members of an Observation panel.
pub type SupportingInfo {
  SupportingInfo(
    extension: Option(Extension),
    id: Option(Dynamic),
    url: Option(Dynamic),
    value_reference: Option(Reference),
  )
}
